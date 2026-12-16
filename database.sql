-- Створення бази SportRental (прокат спорядження) з тестовими даними
-- Якщо база вже є, вона видаляється і створюється заново
USE master;
GO
IF DB_ID(N'SportRental') IS NOT NULL
BEGIN
    ALTER DATABASE SportRental SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE SportRental;
END
GO
CREATE DATABASE SportRental COLLATE Ukrainian_CI_AS;
GO
USE SportRental;
GO

-- таблиці
CREATE TABLE dbo.Users (
    UserID           INT IDENTITY(1,1) NOT NULL,
    FirstName        NVARCHAR(50)  NOT NULL,
    LastName         NVARCHAR(50)  NOT NULL,
    PhoneNumber      NVARCHAR(20)  NULL,
    Email            NVARCHAR(100) NOT NULL,
    RegistrationDate DATE          NOT NULL CONSTRAINT DF_Users_RegistrationDate DEFAULT (GETDATE()),
    UserType         NVARCHAR(20)  NOT NULL,
    CONSTRAINT PK_Users PRIMARY KEY CLUSTERED (UserID),
    CONSTRAINT UQ_Users_Email UNIQUE (Email),
    CONSTRAINT CK_Users_UserType CHECK (UserType IN (N'Клієнт', N'Адміністратор'))
);
GO

CREATE TABLE dbo.EquipmentCategories (
    CategoryID   INT IDENTITY(1,1) NOT NULL,
    CategoryName NVARCHAR(100) NOT NULL,
    Description  NVARCHAR(MAX) NULL,
    Info         NVARCHAR(200) NULL,
    CONSTRAINT PK_EquipmentCategories PRIMARY KEY CLUSTERED (CategoryID)
);
GO

CREATE TABLE dbo.RentalLocations (
    LocationID   INT IDENTITY(1,1) NOT NULL,
    LocationName NVARCHAR(100) NOT NULL,
    LocationType NVARCHAR(30)  NOT NULL,
    Address      NVARCHAR(200) NULL,
    Phone        NVARCHAR(20)  NULL,
    WorkingHours NVARCHAR(50)  NULL,
    CONSTRAINT PK_RentalLocations PRIMARY KEY CLUSTERED (LocationID),
    CONSTRAINT CK_RentalLocations_Type CHECK (LocationType IN (N'Склад', N'Пункт прокату'))
);
GO

CREATE TABLE dbo.Equipment (
    EquipmentID       INT IDENTITY(1,1) NOT NULL,
    CategoryID        INT           NOT NULL,
    EquipmentName     NVARCHAR(100) NOT NULL,
    Description       NVARCHAR(MAX) NULL,
    Brand             NVARCHAR(50)  NULL,
    Model             NVARCHAR(50)  NULL,
    PricePerDay       DECIMAL(10,2) NOT NULL,
    Condition         NVARCHAR(50)  NOT NULL,
    AvailableQuantity INT           NOT NULL,
    IsActive          BIT           NOT NULL CONSTRAINT DF_Equipment_IsActive DEFAULT (1),
    CONSTRAINT PK_Equipment PRIMARY KEY CLUSTERED (EquipmentID),
    CONSTRAINT FK_Equipment_Categories FOREIGN KEY (CategoryID) REFERENCES dbo.EquipmentCategories(CategoryID),
    CONSTRAINT CK_Equipment_Price CHECK (PricePerDay > 0),
    CONSTRAINT CK_Equipment_Condition CHECK (Condition IN (N'Новий', N'Добрий', N'Потребує ремонту')),
    CONSTRAINT CK_Equipment_Quantity CHECK (AvailableQuantity >= 0)
);
GO

CREATE TABLE dbo.Employees (
    EmployeeID INT IDENTITY(1,1) NOT NULL,
    FirstName  NVARCHAR(50)  NOT NULL,
    LastName   NVARCHAR(50)  NOT NULL,
    Address    NVARCHAR(200) NULL,
    Position   NVARCHAR(50)  NULL,
    HireDate   DATE          NOT NULL CONSTRAINT DF_Employees_HireDate DEFAULT (GETDATE()),
    LocationID INT           NOT NULL,
    CONSTRAINT PK_Employees PRIMARY KEY CLUSTERED (EmployeeID),
    CONSTRAINT FK_Employees_Locations FOREIGN KEY (LocationID) REFERENCES dbo.RentalLocations(LocationID)
);
GO

CREATE TABLE dbo.EquipmentStock (
    LocationID  INT NOT NULL,
    EquipmentID INT NOT NULL,
    Quantity    INT NOT NULL,
    CONSTRAINT PK_EquipmentStock PRIMARY KEY CLUSTERED (LocationID, EquipmentID),
    CONSTRAINT FK_EquipmentStock_Locations FOREIGN KEY (LocationID)  REFERENCES dbo.RentalLocations(LocationID),
    CONSTRAINT FK_EquipmentStock_Equipment FOREIGN KEY (EquipmentID) REFERENCES dbo.Equipment(EquipmentID),
    CONSTRAINT CK_EquipmentStock_Quantity CHECK (Quantity >= 0)
);
GO

CREATE TABLE dbo.Orders (
    OrderID     INT IDENTITY(1,1) NOT NULL,
    UserID      INT           NOT NULL,
    OrderDate   DATE          NOT NULL CONSTRAINT DF_Orders_OrderDate DEFAULT (GETDATE()),
    TotalPrice  DECIMAL(10,2) NOT NULL,
    OrderStatus NVARCHAR(20)  NOT NULL,
    CONSTRAINT PK_Orders PRIMARY KEY CLUSTERED (OrderID),
    CONSTRAINT FK_Orders_Users FOREIGN KEY (UserID) REFERENCES dbo.Users(UserID),
    CONSTRAINT CK_Orders_Status CHECK (OrderStatus IN (N'Активний', N'Завершений', N'Скасований'))
);
GO

CREATE TABLE dbo.OrderDetails (
    OrderDetailID INT IDENTITY(1,1) NOT NULL,
    OrderID       INT           NOT NULL,
    EquipmentID   INT           NOT NULL,
    Quantity      INT           NOT NULL,
    PricePerDay   DECIMAL(10,2) NOT NULL,
    RentalDays    INT           NOT NULL,
    CONSTRAINT PK_OrderDetails PRIMARY KEY CLUSTERED (OrderDetailID),
    CONSTRAINT FK_OrderDetails_Orders    FOREIGN KEY (OrderID)     REFERENCES dbo.Orders(OrderID),
    CONSTRAINT FK_OrderDetails_Equipment FOREIGN KEY (EquipmentID) REFERENCES dbo.Equipment(EquipmentID),
    CONSTRAINT CK_OrderDetails_Quantity CHECK (Quantity > 0),
    CONSTRAINT CK_OrderDetails_Days     CHECK (RentalDays > 0),
    CONSTRAINT CK_OrderDetails_Price    CHECK (PricePerDay >= 0)
);
GO

CREATE TABLE dbo.Payments (
    PaymentID     INT IDENTITY(1,1) NOT NULL,
    OrderID       INT           NOT NULL,
    PaymentDate   DATE          NOT NULL CONSTRAINT DF_Payments_PaymentDate DEFAULT (GETDATE()),
    PaymentAmount DECIMAL(10,2) NOT NULL,
    PaymentMethod NVARCHAR(20)  NOT NULL,
    CONSTRAINT PK_Payments PRIMARY KEY CLUSTERED (PaymentID),
    CONSTRAINT FK_Payments_Orders FOREIGN KEY (OrderID) REFERENCES dbo.Orders(OrderID),
    CONSTRAINT CK_Payments_Method CHECK (PaymentMethod IN (N'Готівка', N'Картка', N'Інше')),
    CONSTRAINT CK_Payments_Amount CHECK (PaymentAmount > 0)
);
GO

CREATE TABLE dbo.Maintenance (
    MaintenanceID   INT IDENTITY(1,1) NOT NULL,
    EquipmentID     INT           NOT NULL,
    MaintenanceDate DATE          NOT NULL,
    Description     NVARCHAR(MAX) NULL,
    Cost            DECIMAL(10,2) NULL,
    CONSTRAINT PK_Maintenance PRIMARY KEY CLUSTERED (MaintenanceID),
    CONSTRAINT FK_Maintenance_Equipment FOREIGN KEY (EquipmentID) REFERENCES dbo.Equipment(EquipmentID),
    CONSTRAINT CK_Maintenance_Cost CHECK (Cost IS NULL OR Cost >= 0)
);
GO

CREATE TABLE dbo.EquipmentReservations (
    ReservationID   INT IDENTITY(1,1) NOT NULL,
    UserID          INT          NOT NULL,
    EquipmentID     INT          NOT NULL,
    ReservationDate DATE         NOT NULL CONSTRAINT DF_Reservations_Date DEFAULT (GETDATE()),
    StartDate       DATE         NOT NULL,
    EndDate         DATE         NOT NULL,
    Status          NVARCHAR(20) NOT NULL,
    CONSTRAINT PK_EquipmentReservations PRIMARY KEY CLUSTERED (ReservationID),
    CONSTRAINT FK_Reservations_Users     FOREIGN KEY (UserID)      REFERENCES dbo.Users(UserID),
    CONSTRAINT FK_Reservations_Equipment FOREIGN KEY (EquipmentID) REFERENCES dbo.Equipment(EquipmentID),
    CONSTRAINT CK_Reservations_Status CHECK (Status IN (N'Активний', N'Скасований')),
    CONSTRAINT CK_Reservations_Dates  CHECK (EndDate >= StartDate)
);
GO

CREATE TABLE dbo.Reviews (
    ReviewID    INT IDENTITY(1,1) NOT NULL,
    UserID      INT           NOT NULL,
    EquipmentID INT           NOT NULL,
    ReviewDate  DATE          NOT NULL CONSTRAINT DF_Reviews_ReviewDate DEFAULT (GETDATE()),
    Rating      INT           NOT NULL,
    Comment     NVARCHAR(MAX) NULL,
    CONSTRAINT PK_Reviews PRIMARY KEY CLUSTERED (ReviewID),
    CONSTRAINT FK_Reviews_Users     FOREIGN KEY (UserID)      REFERENCES dbo.Users(UserID),
    CONSTRAINT FK_Reviews_Equipment FOREIGN KEY (EquipmentID) REFERENCES dbo.Equipment(EquipmentID),
    CONSTRAINT UQ_Reviews_User_Equipment UNIQUE (UserID, EquipmentID),
    CONSTRAINT CK_Reviews_Rating CHECK (Rating BETWEEN 1 AND 5)
);
GO

CREATE TABLE dbo.ActionLog (
    LogID      INT IDENTITY(1,1) NOT NULL,
    TableName  NVARCHAR(128) NOT NULL,
    ActionType NVARCHAR(20)  NOT NULL,
    ActionDate DATETIME      NOT NULL CONSTRAINT DF_ActionLog_ActionDate DEFAULT (GETDATE()),
    Details    NVARCHAR(500) NULL
);
GO

CREATE TABLE dbo.Goods (
    Id           INT NOT NULL,
    Label        NVARCHAR(100) NULL,
    Manufacturer NVARCHAR(50)  NULL,
    Price        FLOAT NULL,
    Quantity     INT NULL,
    InputDate    DATE NULL
);
GO

-- тестові дані

INSERT INTO dbo.Users (FirstName, LastName, PhoneNumber, Email, RegistrationDate, UserType) VALUES
(N'Олександр', N'Іваненко', N'+380501110001', N'ivanenko@sportrental.ua', '2025-01-10', N'Адміністратор'),
(N'Дмитро',    N'Лисенко',  N'+380501110002', N'lysenko@mail.ua',         '2025-03-15', N'Клієнт'),
(N'Катерина',  N'Мороз',    N'+380501110003', N'moroz@mail.ua',           '2025-06-02', N'Клієнт'),
(N'Богдан',    N'Гриценко', N'+380501110004', N'hrytsenko@mail.ua',       '2025-08-20', N'Клієнт'),
(N'Юлія',      N'Савчук',   N'+380501110005', N'savchuk@mail.ua',         '2026-01-12', N'Клієнт'),
(N'Максим',    N'Поліщук',  N'+380501110006', N'polishchuk@mail.ua',      '2026-05-30', N'Клієнт');

INSERT INTO dbo.EquipmentCategories (CategoryName, Description) VALUES
(N'Гірськолижне',  N'Лижі, сноуборди та взуття'),
(N'Туристичне',    N'Намети, спальники, рюкзаки'),
(N'Водний спорт',  N'Байдарки та SUP-дошки'),
(N'Велоспорт',     N'Велосипеди та захист'),
(N'Альпінізм',     N'Спорядження для скелелазіння');

INSERT INTO dbo.RentalLocations (LocationName, LocationType, Address, Phone, WorkingHours) VALUES
(N'Центральний склад',      N'Склад',         N'Харків, вул. Сумська 10',                 N'+380572000001', N'09:00-18:00'),
(N'Склад Північний',        N'Склад',         N'Харків, вул. Героїв праці 45',            N'+380572000002', N'09:00-18:00'),
(N'Склад Львів',            N'Склад',         N'Львів, вул. Городоцька 100',              N'+380322000003', N'09:00-18:00'),
(N'Пункт прокату Центр',    N'Пункт прокату', N'Харків, пл. Свободи 5',                   N'+380572000004', N'08:00-20:00'),
(N'Пункт прокату Буковель', N'Пункт прокату', N'Івано-Франківська обл., Буковель',        N'+380342000005', N'08:00-21:00'),
(N'Пункт прокату Одеса',    N'Пункт прокату', N'Одеса, вул. Дерибасівська 12',            N'+380482000006', N'08:00-20:00');

INSERT INTO dbo.Equipment (CategoryID, EquipmentName, Description, Brand, Model, PricePerDay, Condition, AvailableQuantity) VALUES
(1, N'Гірські лижі',          NULL, N'Atomic',        N'Redster',     300, N'Добрий',           8),
(1, N'Сноуборд',              NULL, N'Burton',        N'Custom',      250, N'Новий',            6),
(1, N'Лижні черевики',        NULL, N'Salomon',       N'S/Pro 120',    80, N'Добрий',          10),
(2, N'Намет 4-місний',        NULL, N'MSR',           N'Elixir 4',    150, N'Добрий',           5),
(2, N'Спальний мішок',        NULL, N'Marmot',        N'Trestles',     60, N'Новий',           12),
(2, N'Рюкзак 65 л',           NULL, N'Osprey',        N'Atmos 65',     70, N'Добрий',           9),
(3, N'Байдарка',              NULL, N'Pelican',       N'Sentinel',    200, N'Добрий',           4),
(3, N'SUP-дошка',             NULL, N'Aqua Marina',   N'Beast',       180, N'Новий',            6),
(4, N'Гірський велосипед',    NULL, N'Trek',          N'Marlin 7',    220, N'Новий',            7),
(4, N'Велошолом',             NULL, N'Giro',          N'Register',     25, N'Добрий',          15),
(5, N'Альпіністська обв’язка',NULL, N'Petzl',         N'Corax',        45, N'Потребує ремонту', 8),
(5, N'Льодоруб',              NULL, N'Black Diamond', N'Raven',        55, N'Добрий',           6);

INSERT INTO dbo.Employees (FirstName, LastName, Address, Position, HireDate, LocationID) VALUES
(N'Іван',     N'Петренко',  N'Харків, вул. Сумська 15',                    N'Manager',   '2024-02-01', 1),
(N'Олена',    N'Коваль',    N'Харків, пр. Науки 20',                       N'Працівник', '2024-05-10', 1),
(N'Андрій',   N'Мельник',   N'Львів, вул. Личаківська 8',                  N'Manager',   '2024-03-15', 3),
(N'Марія',    N'Шевченко',  N'Київ, вул. Хрещатик 1',                      N'Працівник', '2025-01-20', 4),
(N'Сергій',   N'Бондар',    N'Івано-Франківськ, вул. Незалежності 3',      N'Manager',   '2024-11-05', 5),
(N'Наталія',  N'Ткаченко',  N'Одеса, вул. Преображенська 7',               N'Працівник', '2025-04-18', 6);

INSERT INTO dbo.EquipmentStock (LocationID, EquipmentID, Quantity) VALUES
(1,1,5),(5,1,3),
(1,2,2),(5,2,4),
(1,3,6),(5,3,4),
(2,4,3),(4,4,2),
(1,5,4),(2,5,5),(4,5,3),
(2,6,4),(4,6,5),
(3,7,2),(6,7,2),
(3,8,3),(6,8,3),
(2,9,4),(4,9,3),
(1,10,7),(4,10,5),(3,10,3),
(2,11,5),(3,11,3),
(1,12,4),(2,12,2);

INSERT INTO dbo.Orders (UserID, OrderDate, TotalPrice, OrderStatus) VALUES
(2, '2026-09-01', 2280, N'Завершений'),
(3, '2026-09-05', 1350, N'Завершений'),
(4, '2026-09-10',  980, N'Завершений'),
(5, '2026-09-20', 1520, N'Завершений'),
(6, '2026-10-10', 2240, N'Активний'),
(2, '2026-10-15',  465, N'Скасований');

INSERT INTO dbo.OrderDetails (OrderID, EquipmentID, Quantity, PricePerDay, RentalDays) VALUES
(1, 1, 2, 300, 3),(1, 3, 2,  80, 3),
(2, 4, 1, 150, 5),(2, 5, 2,  60, 5),
(3, 9, 2, 220, 2),(3,10, 2,  25, 2),
(4, 7, 1, 200, 4),(4, 8, 1, 180, 4),
(5, 2, 1, 250, 7),(5, 6, 1,  70, 7),
(6,12, 2,  55, 3),(6,11, 1,  45, 3);

INSERT INTO dbo.Payments (OrderID, PaymentDate, PaymentAmount, PaymentMethod) VALUES
(1, '2026-09-01', 2280, N'Картка'),
(2, '2026-09-05', 1350, N'Готівка'),
(3, '2026-09-10',  980, N'Картка'),
(4, '2026-09-20', 1520, N'Картка'),
(5, '2026-10-10', 1000, N'Картка'),
(5, '2026-10-12', 1240, N'Готівка');

INSERT INTO dbo.Maintenance (EquipmentID, MaintenanceDate, Description, Cost) VALUES
(11, '2026-08-20', N'Заміна страхувальних петель', 300),
(1,  '2026-08-25', N'Заточування кантів',          150),
(7,  '2026-09-02', N'Ремонт днища',                 400),
(4,  '2026-09-15', N'Проклеювання швів',            200),
(9,  '2026-09-25', N'Сервіс гальм',                 250),
(2,  '2026-10-01', N'Налаштування кріплень',        100);

INSERT INTO dbo.EquipmentReservations (UserID, EquipmentID, ReservationDate, StartDate, EndDate, Status) VALUES
(2, 1, '2026-10-01', '2026-12-20', '2026-12-27', N'Активний'),
(3, 2, '2026-10-05', '2026-12-22', '2026-12-29', N'Активний'),
(4, 8, '2026-10-06', '2027-06-10', '2027-06-14', N'Активний'),
(5, 4, '2026-10-08', '2026-11-01', '2026-11-03', N'Скасований'),
(6, 9, '2026-10-12', '2026-11-05', '2026-11-08', N'Активний'),
(2, 5, '2026-10-14', '2026-12-20', '2026-12-27', N'Активний');

INSERT INTO dbo.Reviews (UserID, EquipmentID, ReviewDate, Rating, Comment) VALUES
(2, 1, '2026-09-05', 5, N'Чудові лижі'),
(2, 3, '2026-09-05', 4, N'Зручні черевики'),
(3, 4, '2026-09-12', 5, N'Намет легкий і теплий'),
(3, 5, '2026-09-12', 3, N'Трохи холодний'),
(4, 9, '2026-09-13', 5, N'Відмінний велосипед'),
(5, 7, '2026-09-25', 4, N'Добра байдарка');
GO

-- процедури і функції (ЛР1)

CREATE OR ALTER PROCEDURE dbo.usp_InsertCategory
    @CategoryName NVARCHAR(100),
    @Description  NVARCHAR(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.EquipmentCategories (CategoryName, Description)
    VALUES (@CategoryName, @Description);

    SELECT CategoryID, CategoryName, Description
    FROM dbo.EquipmentCategories
    WHERE CategoryID = SCOPE_IDENTITY();
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_AddOrderItem
    @OrderID     INT,
    @EquipmentID INT,
    @Quantity    INT = 1,
    @RentalDays  INT = 1
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @Price     DECIMAL(10,2),
            @Available INT,
            @InOrder   INT;

    SELECT @Price = PricePerDay, @Available = AvailableQuantity
    FROM dbo.Equipment
    WHERE EquipmentID = @EquipmentID AND IsActive = 1;

    IF @Price IS NULL
    BEGIN
        PRINT CONCAT(N'Немає спорядження з номером ', @EquipmentID);
        RETURN 1;
    END

    IF NOT EXISTS (SELECT 1 FROM dbo.Orders
                   WHERE OrderID = @OrderID AND OrderStatus = N'Активний')
    BEGIN
        PRINT CONCAT(N'Немає активного замовлення з номером ', @OrderID);
        RETURN 2;
    END

    IF @Quantity IS NULL OR @Quantity < 1 OR @RentalDays IS NULL OR @RentalDays < 1
    BEGIN
        PRINT N'Кількість і строк прокату мають бути не меншими за 1';
        RETURN 3;
    END

    SELECT @InOrder = ISNULL(SUM(Quantity), 0)
    FROM dbo.OrderDetails
    WHERE OrderID = @OrderID AND EquipmentID = @EquipmentID;

    IF @InOrder + @Quantity > @Available
    BEGIN
        PRINT CONCAT(N'Недостатньо спорядження. Доступно: ', @Available,
                     N', уже в замовленні: ', @InOrder);
        RETURN 4;
    END

    BEGIN TRANSACTION;

    UPDATE TOP (1) dbo.OrderDetails
    SET Quantity = Quantity + @Quantity
    WHERE OrderID = @OrderID AND EquipmentID = @EquipmentID AND RentalDays = @RentalDays;

    IF @@ROWCOUNT = 0
    BEGIN
        INSERT INTO dbo.OrderDetails (OrderID, EquipmentID, Quantity, PricePerDay, RentalDays)
        VALUES (@OrderID, @EquipmentID, @Quantity, @Price, @RentalDays);
    END

    UPDATE dbo.Orders
    SET TotalPrice = (SELECT SUM(Quantity * PricePerDay * RentalDays)
                      FROM dbo.OrderDetails WHERE OrderID = @OrderID)
    WHERE OrderID = @OrderID;

    COMMIT TRANSACTION;

    PRINT CONCAT(N'Замовлення ', @OrderID, N': додано спорядження ', @EquipmentID);
    RETURN 0;
END
GO

CREATE OR ALTER FUNCTION dbo.fn_CountBelowAvgPrice ()
RETURNS INT
AS
BEGIN
    RETURN (SELECT COUNT(*) FROM dbo.Equipment
            WHERE PricePerDay < (SELECT AVG(PricePerDay) FROM dbo.Equipment));
END
GO

CREATE OR ALTER FUNCTION dbo.fn_CountCheaperThan (@Price DECIMAL(10,2))
RETURNS INT
AS
BEGIN
    RETURN (SELECT COUNT(*) FROM dbo.Equipment WHERE PricePerDay < @Price);
END
GO

CREATE OR ALTER FUNCTION dbo.fn_CountEmployeesByRegion (@Region NVARCHAR(200))
RETURNS INT
AS
BEGIN
    RETURN (SELECT COUNT(*) FROM dbo.Employees
            WHERE CHARINDEX(@Region, Address) > 0);
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_MarkPriceGroups
    @CategoryID INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @Min  DECIMAL(10,2),
            @Max  DECIMAL(10,2),
            @Low  DECIMAL(12,4),
            @High DECIMAL(12,4);

    IF NOT EXISTS (SELECT 1 FROM dbo.EquipmentCategories WHERE CategoryID = @CategoryID)
    BEGIN
        PRINT CONCAT(N'Категорії з номером ', @CategoryID, N' не існує');
        RETURN 1;
    END

    SELECT @Min = MIN(PricePerDay), @Max = MAX(PricePerDay)
    FROM dbo.Equipment
    WHERE CategoryID = @CategoryID AND IsActive = 1;

    IF @Min IS NULL
    BEGIN
        PRINT N'У категорії немає товарів';
        RETURN 2;
    END

    SET @Low  = @Min + (@Max - @Min) * 0.25;
    SET @High = @Max - (@Max - @Min) * 0.25;

    BEGIN TRANSACTION;

    UPDATE dbo.Equipment
    SET Description = CASE
            WHEN Description IN (N'Дорогий товар', N'Дешевий товар') THEN NULL
            ELSE LEFT(Description, LEN(Description) - 15)
        END
    WHERE CategoryID = @CategoryID
      AND (Description IN (N'Дорогий товар', N'Дешевий товар')
           OR Description LIKE N'%; Дорогий товар'
           OR Description LIKE N'%; Дешевий товар');

    IF @Min < @Max
    BEGIN
        UPDATE dbo.Equipment
        SET Description = CONCAT(Description + N'; ',
                CASE WHEN PricePerDay >= @High THEN N'Дорогий товар'
                     ELSE N'Дешевий товар' END)
        WHERE CategoryID = @CategoryID
          AND IsActive = 1
          AND (PricePerDay >= @High OR PricePerDay <= @Low);
    END
    ELSE
    BEGIN
        PRINT N'Усі ціни в категорії однакові, групи не визначаються';
    END

    COMMIT TRANSACTION;

    SELECT @Min AS MinPrice, @Low AS LowBound, @High AS HighBound, @Max AS MaxPrice;

    SELECT EquipmentID, EquipmentName, PricePerDay, Description
    FROM dbo.Equipment
    WHERE CategoryID = @CategoryID AND IsActive = 1
    ORDER BY PricePerDay DESC;

    RETURN 0;
END
GO

-- тригери (ЛР2)

IF OBJECT_ID(N'dbo.OrderLogs', N'U') IS NULL
    CREATE TABLE dbo.OrderLogs (
        Id         INT IDENTITY(1,1) NOT NULL,
        OrderID    INT      NOT NULL,
        ModifyDate DATETIME NOT NULL,
        CONSTRAINT PK_OrderLogs PRIMARY KEY (Id)
    );
GO

CREATE OR ALTER TRIGGER dbo.TR_Orders_Log
ON dbo.Orders
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.OrderLogs (OrderID, ModifyDate)
    SELECT OrderID, GETDATE()
    FROM inserted;
END
GO

CREATE OR ALTER TRIGGER dbo.TR_Equipment_WorkdaysOnly
ON dbo.Equipment
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM inserted) RETURN;

    IF (DATEPART(WEEKDAY, GETDATE()) + @@DATEFIRST) % 7 IN (0, 1)
    BEGIN
        INSERT INTO dbo.ActionLog (TableName, ActionType, Details)
        SELECT N'Equipment', N'BLOCKED_INSERT',
               CONCAT(N'Спроба додати "', EquipmentName, N'", користувач ', ORIGINAL_LOGIN())
        FROM inserted;

        RAISERROR (N'Додавати спорядження в суботу та неділю не можна', 16, 1);
        RETURN;
    END

    INSERT INTO dbo.Equipment (CategoryID, EquipmentName, Description, Brand, Model,
                               PricePerDay, Condition, AvailableQuantity, IsActive)
    SELECT CategoryID, EquipmentName, Description, Brand, Model,
           PricePerDay, Condition, AvailableQuantity, ISNULL(IsActive, 1)
    FROM inserted;
END
GO

CREATE OR ALTER TRIGGER dbo.TR_Equipment_KeepLastItem
ON dbo.Equipment
AFTER UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM deleted) RETURN;

    IF EXISTS (SELECT 1 FROM inserted)
       AND NOT (UPDATE(AvailableQuantity) OR UPDATE(IsActive) OR UPDATE(CategoryID))
        RETURN;

    DECLARE @Category NVARCHAR(100),
            @Message  NVARCHAR(2048);

    SELECT TOP (1) @Category = c.CategoryName
    FROM deleted AS d
    JOIN dbo.EquipmentCategories AS c ON c.CategoryID = d.CategoryID
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Equipment AS e
                      WHERE e.CategoryID = d.CategoryID)
       OR (d.IsActive = 1 AND d.AvailableQuantity > 0
           AND NOT EXISTS (SELECT 1 FROM dbo.Equipment AS e
                           WHERE e.CategoryID = d.CategoryID
                             AND e.IsActive = 1
                             AND e.AvailableQuantity > 0));

    IF @Category IS NOT NULL
    BEGIN
        SET @Message = CONCAT(N'Операцію відхилено: у категорії "', @Category,
                              N'" має лишитися хоча б один товар');
        THROW 50002, @Message, 1;
    END
END
GO

-- функція і процедура для веб-застосунку (ЛР3)

CREATE OR ALTER FUNCTION dbo.fn_EmployeesByRegion (@Region NVARCHAR(200))
RETURNS TABLE
AS
RETURN
(
    SELECT e.EmployeeID, e.FirstName, e.LastName, e.Position,
           e.Address, e.HireDate, l.LocationName
    FROM dbo.Employees AS e
    JOIN dbo.RentalLocations AS l ON l.LocationID = e.LocationID
    WHERE CHARINDEX(@Region, e.Address) > 0
);
GO

CREATE OR ALTER PROCEDURE dbo.usp_AddOrderItemStrict
    @OrderID     INT,
    @EquipmentID INT,
    @Quantity    INT = 1,
    @RentalDays  INT = 1
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Result  INT,
            @Message NVARCHAR(2048);

    EXEC @Result = dbo.usp_AddOrderItem
         @OrderID     = @OrderID,
         @EquipmentID = @EquipmentID,
         @Quantity    = @Quantity,
         @RentalDays  = @RentalDays;

    IF @Result = 0 RETURN 0;

    IF @Result = 1
    BEGIN
        SET @Message = CONCAT(N'Немає спорядження з номером ', @EquipmentID);
        THROW 50010, @Message, 1;
    END

    IF @Result = 2
    BEGIN
        SET @Message = CONCAT(N'Немає активного замовлення з номером ', @OrderID);
        THROW 50011, @Message, 1;
    END

    IF @Result = 3
        THROW 50012, N'Кількість і строк прокату мають бути не меншими за 1', 1;

    IF @Result = 4
        THROW 50013, N'Недостатньо спорядження', 1;

    THROW 50014, N'Невідомий результат процедури usp_AddOrderItem', 1;
END
GO
