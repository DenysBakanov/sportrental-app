import re

from django.db import DatabaseError
from drf_spectacular.types import OpenApiTypes
from drf_spectacular.utils import OpenApiParameter, extend_schema
from rest_framework import generics
from rest_framework.decorators import api_view
from rest_framework.response import Response

from . import db
from .models import Category, Equipment, Order
from .serializers import (
    CategorySerializer,
    EquipmentDetailSerializer,
    EquipmentSerializer,
    NewCategorySerializer,
    NewOrderItemSerializer,
    OrderSerializer,
)

# номери помилок з процедур і тригерів -> HTTP статус
ERROR_STATUS = {
    50002: 409,
    50010: 404,
    50011: 409,
    50012: 400,
    50013: 409,
    50014: 500,
}


def db_error_response(error):
    # текст помилки виглядає як "...[SQL Server]Недостатньо спорядження (50013)..."
    match = re.search(r"\[SQL Server\]([^\[]*?) \((5\d{4})\)", str(error))
    if not match:
        return Response({"detail": "Помилка бази даних"}, status=500)
    code = int(match.group(2))
    return Response({"code": code, "detail": match.group(1)}, status=ERROR_STATUS.get(code, 400))


# GET - список категорій через ORM, POST - нова категорія через процедуру usp_InsertCategory
class CategoryList(generics.ListAPIView):
    queryset = Category.objects.all()
    serializer_class = CategorySerializer

    @extend_schema(request=NewCategorySerializer)
    def post(self, request):
        serializer = NewCategorySerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        name = serializer.validated_data["category_name"]
        # порожній опис зберігаємо в БД як NULL
        description = serializer.validated_data.get("description") or None
        try:
            category = db.insert_category(name, description)
        except DatabaseError as e:
            return db_error_response(e)
        return Response(category, status=201)


@extend_schema(parameters=[OpenApiParameter("category_id", int)])
class EquipmentList(generics.ListAPIView):
    serializer_class = EquipmentSerializer

    def get_queryset(self):
        # select_related, щоб назви категорій підтягнулись одним запитом, а не окремо для кожного товару
        equipment = Equipment.objects.select_related("category")
        category_id = self.request.query_params.get("category_id", "")
        # якщо передали не число, фільтр просто не застосовуємо
        if category_id.isdigit():
            equipment = equipment.filter(category_id=category_id)
        return equipment


@extend_schema(responses=EquipmentDetailSerializer)
@api_view(["GET"])
def equipment_detail(request, pk):
    # товар і всі його прокати (OrderDetails + Orders + Users) на одній сторінці
    equipment = (
        Equipment.objects.select_related("category")
        .prefetch_related("rentals__order__user")
        .filter(pk=pk)
        .first()
    )
    if equipment is None:
        return Response({"detail": "Спорядження не знайдено"}, status=404)
    return Response(EquipmentDetailSerializer(equipment).data)


@extend_schema(request=None, responses=OpenApiTypes.OBJECT)
@api_view(["POST"])
def deactivate_equipment(request, pk):
    # запис не видаляємо, а лише ставимо IsActive = 0
    equipment = Equipment.objects.filter(pk=pk).first()
    if equipment is None:
        return Response({"detail": "Спорядження не знайдено"}, status=404)
    if not equipment.is_active:
        return Response({"detail": "Спорядження вже деактивоване"}, status=409)
    try:
        # якщо це останній активний товар у категорії, тригер TR_Equipment_KeepLastItem кине помилку 50002
        Equipment.objects.filter(pk=pk).update(is_active=False)
    except DatabaseError as e:
        return db_error_response(e)
    return Response({"equipment_id": pk, "is_active": False})


@extend_schema(parameters=[OpenApiParameter("status", str, enum=["Активний", "Завершений", "Скасований"])])
class OrderList(generics.ListAPIView):
    serializer_class = OrderSerializer

    def get_queryset(self):
        # prefetch_related завантажує рядки всіх замовлень окремим запитом, а не для кожного замовлення
        orders = Order.objects.select_related("user").prefetch_related("items__equipment")
        status = self.request.query_params.get("status")
        if status:
            orders = orders.filter(order_status=status)
        return orders


@extend_schema(request=NewOrderItemSerializer, responses=OpenApiTypes.OBJECT)
@api_view(["POST"])
def add_order_item(request, order_id):
    # додавання спорядження в замовлення через процедуру usp_AddOrderItemStrict
    serializer = NewOrderItemSerializer(data=request.data)
    serializer.is_valid(raise_exception=True)
    data = serializer.validated_data
    # чи є замовлення, чи вистачає товару і т.д. перевіряє сама процедура і кидає THROW
    try:
        db.add_order_item(order_id, data["equipment_id"], data["quantity"], data["rental_days"])
    except DatabaseError as e:
        return db_error_response(e)
    return Response({"order_id": order_id, **data}, status=201)


# параметр region, щоб його можна було ввести в Swagger
region_param = OpenApiParameter("region", str, required=True, description="Напр. Харків")


@extend_schema(parameters=[region_param], responses=OpenApiTypes.OBJECT)
@api_view(["GET"])
def employees_count(request):
    # скалярна функція fn_CountEmployeesByRegion
    region = request.query_params.get("region", "").strip()
    if not region:
        return Response({"detail": "Вкажіть регіон"}, status=400)
    return Response({"region": region, "count": db.count_employees_by_region(region)})


@extend_schema(parameters=[region_param], responses=OpenApiTypes.OBJECT)
@api_view(["GET"])
def employees_list(request):
    # таблична функція fn_EmployeesByRegion
    region = request.query_params.get("region", "").strip()
    if not region:
        return Response({"detail": "Вкажіть регіон"}, status=400)
    return Response(db.employees_by_region(region))
