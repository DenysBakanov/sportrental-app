# моделі зроблені через inspectdb, таблиці вже є в БД, тому managed = False
from django.db import models


class Category(models.Model):
    category_id = models.AutoField(db_column="CategoryID", primary_key=True)
    category_name = models.CharField(db_column="CategoryName", max_length=100)
    description = models.TextField(db_column="Description", blank=True, null=True)
    info = models.CharField(db_column="Info", max_length=200, blank=True, null=True)

    class Meta:
        managed = False
        db_table = "EquipmentCategories"
        ordering = ["category_name"]

    def __str__(self):
        return self.category_name


class Equipment(models.Model):
    equipment_id = models.AutoField(db_column="EquipmentID", primary_key=True)
    category = models.ForeignKey(Category, models.DO_NOTHING, db_column="CategoryID", related_name="equipment")
    equipment_name = models.CharField(db_column="EquipmentName", max_length=100)
    description = models.TextField(db_column="Description", blank=True, null=True)
    brand = models.CharField(db_column="Brand", max_length=50, blank=True, null=True)
    model = models.CharField(db_column="Model", max_length=50, blank=True, null=True)
    price_per_day = models.DecimalField(db_column="PricePerDay", max_digits=10, decimal_places=2)
    condition = models.CharField(db_column="Condition", max_length=50)
    available_quantity = models.IntegerField(db_column="AvailableQuantity")
    is_active = models.BooleanField(db_column="IsActive")

    class Meta:
        managed = False
        db_table = "Equipment"
        ordering = ["equipment_name"]

    def __str__(self):
        return self.equipment_name


class User(models.Model):
    user_id = models.AutoField(db_column="UserID", primary_key=True)
    first_name = models.CharField(db_column="FirstName", max_length=50)
    last_name = models.CharField(db_column="LastName", max_length=50)
    phone_number = models.CharField(db_column="PhoneNumber", max_length=20, blank=True, null=True)
    email = models.CharField(db_column="Email", unique=True, max_length=100)
    registration_date = models.DateField(db_column="RegistrationDate")
    user_type = models.CharField(db_column="UserType", max_length=20)

    class Meta:
        managed = False
        db_table = "Users"

    def __str__(self):
        return self.full_name

    @property
    def full_name(self):
        # прізвище та ім'я клієнта для таблиць на сторінках
        return f"{self.last_name} {self.first_name}"


class Order(models.Model):
    order_id = models.AutoField(db_column="OrderID", primary_key=True)
    user = models.ForeignKey(User, models.DO_NOTHING, db_column="UserID", related_name="orders")
    order_date = models.DateField(db_column="OrderDate")
    total_price = models.DecimalField(db_column="TotalPrice", max_digits=10, decimal_places=2)
    order_status = models.CharField(db_column="OrderStatus", max_length=20)

    class Meta:
        managed = False
        db_table = "Orders"
        ordering = ["-order_date", "-order_id"]

    def __str__(self):
        return f"Замовлення №{self.order_id}"


class OrderDetail(models.Model):
    order_detail_id = models.AutoField(db_column="OrderDetailID", primary_key=True)
    order = models.ForeignKey(Order, models.DO_NOTHING, db_column="OrderID", related_name="items")
    equipment = models.ForeignKey(Equipment, models.DO_NOTHING, db_column="EquipmentID", related_name="rentals")
    quantity = models.IntegerField(db_column="Quantity")
    price_per_day = models.DecimalField(db_column="PricePerDay", max_digits=10, decimal_places=2)
    rental_days = models.IntegerField(db_column="RentalDays")

    class Meta:
        managed = False
        db_table = "OrderDetails"
        ordering = ["order_detail_id"]

    @property
    def line_total(self):
        # сума рядка: кількість * ціна за день * кількість днів
        return self.quantity * self.price_per_day * self.rental_days


class RentalLocation(models.Model):
    location_id = models.AutoField(db_column="LocationID", primary_key=True)
    location_name = models.CharField(db_column="LocationName", max_length=100)
    location_type = models.CharField(db_column="LocationType", max_length=30)
    address = models.CharField(db_column="Address", max_length=200, blank=True, null=True)
    phone = models.CharField(db_column="Phone", max_length=20, blank=True, null=True)
    working_hours = models.CharField(db_column="WorkingHours", max_length=50, blank=True, null=True)

    class Meta:
        managed = False
        db_table = "RentalLocations"

    def __str__(self):
        return self.location_name


class Employee(models.Model):
    employee_id = models.AutoField(db_column="EmployeeID", primary_key=True)
    first_name = models.CharField(db_column="FirstName", max_length=50)
    last_name = models.CharField(db_column="LastName", max_length=50)
    address = models.CharField(db_column="Address", max_length=200, blank=True, null=True)
    position = models.CharField(db_column="Position", max_length=50, blank=True, null=True)
    hire_date = models.DateField(db_column="HireDate")
    location = models.ForeignKey(RentalLocation, models.DO_NOTHING, db_column="LocationID", related_name="employees")

    class Meta:
        managed = False
        db_table = "Employees"
        ordering = ["last_name", "first_name"]

    def __str__(self):
        return f"{self.last_name} {self.first_name}"
