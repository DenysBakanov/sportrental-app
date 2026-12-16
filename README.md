# SportRental

Лабораторна робота №3 з СРБД. Веб-застосунок для бази даних «Прокат спорядження»: є REST API на Django і кілька сторінок, які з ним працюють (список спорядження, картка товару, замовлення, працівники).

## Що використовував

- Python 3.14
- Django 5.2 + Django REST Framework 3.18
- drf-spectacular (Swagger з документацією API)
- MS SQL Server, підключення через mssql-django і pyodbc (ODBC Driver 17 for SQL Server)
- HTML-шаблони Django, JavaScript (fetch) і Bootstrap 5.3

## Як запустити

Потрібен MS SQL Server і ODBC Driver 17. Підключення йде через Windows-автентифікацію, тому логін і пароль не потрібні.

1. Створити базу: відкрити `database.sql` в SSMS і виконати його цілком. Скрипт створює базу `SportRental` з таблицями, тестовими даними, процедурами, функціями і тригерами. Якщо така база вже є, вона буде видалена і створена заново.
2. Створити віртуальне оточення і поставити залежності:
   ```powershell
   py -3.14 -m venv .venv
   .venv\Scripts\Activate.ps1
   pip install -r requirements.txt
   ```
3. Скопіювати `.env.example` в `.env`. Якщо SQL Server стоїть як іменований екземпляр, поміняти `DB_HOST`, наприклад на `localhost\SQLEXPRESS`. `DJANGO_DEBUG=1` краще не чіпати, бо без нього `runserver` не віддає статику і сторінки будуть без стилів.
4. Запустити сервер:
   ```powershell
   python manage.py runserver
   ```
5. Відкрити в браузері http://127.0.0.1:8000/. Документація API тут: http://127.0.0.1:8000/api/docs

`migrate` запускати не треба: таблиці вже є в базі, а моделі в Django зроблені з `managed = False`.
