from django.urls import path

from . import views

urlpatterns = [
    path("categories", views.CategoryList.as_view()),
    path("equipment", views.EquipmentList.as_view()),
    path("equipment/<int:pk>", views.equipment_detail),
    path("equipment/<int:pk>/deactivate", views.deactivate_equipment),
    path("orders", views.OrderList.as_view()),
    path("orders/<int:order_id>/items", views.add_order_item),
    path("employees/count", views.employees_count),
    path("employees", views.employees_list),
]
