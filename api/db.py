# тут усі виклики процедур і функцій БД, параметри передаються через %s
from django.db import connection


def run_sql(sql, params):
    # повертає рядки першого набору результатів як список словників
    rows = []
    with connection.cursor() as cursor:
        cursor.execute(sql, params)
        # треба пройти всі набори результатів, інакше помилка з THROW може загубитися
        while True:
            if cursor.description and not rows:
                columns = [col[0] for col in cursor.description]
                rows = [dict(zip(columns, row)) for row in cursor.fetchall()]
            if not cursor.nextset():
                break
    return rows


def insert_category(name, description):
    rows = run_sql("EXEC dbo.usp_InsertCategory @CategoryName = %s, @Description = %s", [name, description])
    # процедура повертає новий запис, перейменовуємо поля так, як вони називаються в API
    row = rows[0]
    return {
        "category_id": row["CategoryID"],
        "category_name": row["CategoryName"],
        "description": row["Description"],
    }


def add_order_item(order_id, equipment_id, quantity, rental_days):
    run_sql(
        "EXEC dbo.usp_AddOrderItemStrict @OrderID = %s, @EquipmentID = %s, @Quantity = %s, @RentalDays = %s",
        [order_id, equipment_id, quantity, rental_days],
    )


def count_employees_by_region(region):
    rows = run_sql("SELECT dbo.fn_CountEmployeesByRegion(%s) AS cnt", [region])
    return rows[0]["cnt"]


def employees_by_region(region):
    return run_sql(
        """
        SELECT EmployeeID AS employee_id, FirstName AS first_name, LastName AS last_name,
               Position AS position, Address AS address, HireDate AS hire_date,
               LocationName AS location_name
        FROM dbo.fn_EmployeesByRegion(%s)
        ORDER BY LastName, FirstName
        """,
        [region],
    )
