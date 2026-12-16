from rest_framework import serializers

from .models import Category, Equipment, Order, OrderDetail


class CategorySerializer(serializers.ModelSerializer):
    class Meta:
        model = Category
        fields = ["category_id", "category_name", "description"]


class EquipmentSerializer(serializers.ModelSerializer):
    category_id = serializers.IntegerField(read_only=True)
    category_name = serializers.CharField(source="category.category_name", read_only=True)

    class Meta:
        model = Equipment
        fields = [
            "equipment_id", "equipment_name", "category_id", "category_name", "brand", "model",
            "price_per_day", "condition", "available_quantity", "is_active",
        ]


# один прокат для картки товару: дані беремо із замовлення і клієнта
class RentalSerializer(serializers.ModelSerializer):
    order_id = serializers.IntegerField(read_only=True)
    order_date = serializers.DateField(source="order.order_date", read_only=True)
    order_status = serializers.CharField(source="order.order_status", read_only=True)
    customer = serializers.CharField(source="order.user.full_name", read_only=True)
    line_total = serializers.DecimalField(max_digits=14, decimal_places=2, read_only=True)

    class Meta:
        model = OrderDetail
        fields = [
            "order_id", "order_date", "order_status", "customer", "quantity", "rental_days",
            "price_per_day", "line_total",
        ]


# те саме, що EquipmentSerializer, плюс опис і список прокатів
class EquipmentDetailSerializer(EquipmentSerializer):
    rentals = RentalSerializer(many=True, read_only=True)

    class Meta(EquipmentSerializer.Meta):
        fields = EquipmentSerializer.Meta.fields + ["description", "rentals"]


class OrderItemSerializer(serializers.ModelSerializer):
    equipment_id = serializers.IntegerField(read_only=True)
    equipment_name = serializers.CharField(source="equipment.equipment_name", read_only=True)

    class Meta:
        model = OrderDetail
        fields = ["equipment_id", "equipment_name", "quantity", "rental_days", "price_per_day"]


class OrderSerializer(serializers.ModelSerializer):
    customer = serializers.CharField(source="user.full_name", read_only=True)
    items = OrderItemSerializer(many=True, read_only=True)

    class Meta:
        model = Order
        fields = ["order_id", "order_date", "order_status", "total_price", "customer", "items"]


# далі серіалізатори для тіла POST-запитів
class NewCategorySerializer(serializers.Serializer):
    category_name = serializers.CharField(max_length=100)
    description = serializers.CharField(required=False, allow_blank=True)


# кількість і дні не перевіряємо тут, це робить процедура (помилка 50012)
class NewOrderItemSerializer(serializers.Serializer):
    equipment_id = serializers.IntegerField()
    quantity = serializers.IntegerField(default=1)
    rental_days = serializers.IntegerField(default=1)
