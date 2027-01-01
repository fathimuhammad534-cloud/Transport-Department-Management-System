/* ============================================================================
   TDMS (Transport Department Management System) - Shared SQL Server Schema
   Seri Harmoni Resort & Convention Centre
   ----------------------------------------------------------------------------
   NOTA PENGGUNAAN:
   1. Untuk SQL Server tempatan (LocalDB / SSMS / Express):
      Jalankan keseluruhan skrip ini sekali gus (F5).
   2. Untuk hosting (MonsterASP.NET):
      Komenkan / padam blok "CREATE DATABASE" & "USE TDMS_DB" di bawah,
      sebab hosting dah sediakan nama database sendiri.
   3. JANGAN jalankan semula bahagian DROP TABLE pada data sebenar nanti —
      ia hanya untuk setup awal / reset semasa pembangunan.
   ============================================================================ */

-- [BLOK LOKAL SAHAJA - Komenkan bila upload ke hosting MonsterASP.NET]
IF DB_ID(N'TDMS_DB') IS NULL
BEGIN
    CREATE DATABASE TDMS_DB;
END
GO

USE TDMS_DB;
GO

/* ============================================================================
   1. RESET OBJEK LAMA (ikut susunan Foreign Key terbalik)
   ============================================================================ */
DROP VIEW  IF EXISTS dbo.vw_TripDetails;
DROP TABLE IF EXISTS dbo.Bookings;
DROP TABLE IF EXISTS dbo.Trips;
DROP TABLE IF EXISTS dbo.Drivers;
DROP TABLE IF EXISTS dbo.Vehicles;
DROP TABLE IF EXISTS dbo.Routes;
DROP TABLE IF EXISTS dbo.Users;
GO

/* ============================================================================
   2. CREATE TABLES
   ============================================================================ */

-- 2.1 USERS (Login & Akaun Penumpang / Staf)
CREATE TABLE dbo.Users (
    UserId        INT IDENTITY(1,1) PRIMARY KEY,
    FullName      NVARCHAR(100) NOT NULL,
    Email         NVARCHAR(120) NOT NULL UNIQUE,
    Phone         NVARCHAR(30)  NULL,
    PasswordSalt  VARCHAR(32)   NOT NULL,
    PasswordHash  VARCHAR(64)   NOT NULL,   -- SHA-256 hex (uppercase) bagi (PasswordSalt + Password)
    Role          VARCHAR(20)   NOT NULL
                  CHECK (Role IN ('Admin', 'Coordinator', 'Passenger')),
    PassengerType NVARCHAR(40)  NULL
                  CHECK (PassengerType IS NULL OR PassengerType IN ('Hotel Guest', 'Conference Delegate', 'VIP Guest', 'Staff')),
    IsActive      BIT           NOT NULL DEFAULT 1,
    CreatedAt     DATETIME2     NOT NULL DEFAULT SYSUTCDATETIME()
);

-- 2.2 ROUTES (Modul Aziq: Routes.aspx)
CREATE TABLE dbo.Routes (
    RouteCode      VARCHAR(10)   PRIMARY KEY,
    Origin         NVARCHAR(80)  NOT NULL,
    Destination    NVARCHAR(80)  NOT NULL,
    Category       NVARCHAR(40)  NOT NULL
                   CHECK (Category IN ('Commuter Link', 'Airport Transfer', 'City Shuttle', 'Internal Resort')),
    Stops          NVARCHAR(400) NOT NULL,
    DistanceKm     DECIMAL(6,1)  NOT NULL CHECK (DistanceKm > 0),
    DurationMins   INT           NOT NULL CHECK (DurationMins > 0),
    Frequency      NVARCHAR(40)  NOT NULL DEFAULT N'On demand',
    OperatingHours NVARCHAR(40)  NOT NULL DEFAULT N'06:00 – 22:00',
    Fare           DECIMAL(10,2) NOT NULL DEFAULT 0.00 CHECK (Fare >= 0),
    Status         VARCHAR(20)   NOT NULL DEFAULT 'Active'
                   CHECK (Status IN ('Active', 'Peak Only', 'Seasonal', 'Maintenance', 'Inactive')),
    CreatedAt      DATETIME2     NOT NULL DEFAULT SYSUTCDATETIME()
);

-- 2.3 VEHICLES (Modul Fathi: VehicleAssignment.aspx)
CREATE TABLE dbo.Vehicles (
    VehicleId   INT IDENTITY(1,1) PRIMARY KEY,
    PlateNumber VARCHAR(20)   NOT NULL UNIQUE,
    VehicleName NVARCHAR(80)  NOT NULL,
    VehicleType NVARCHAR(40)  NOT NULL
                CHECK (VehicleType IN ('Van', 'Coach', 'Bus', 'MPV', 'SUV')),
    Capacity    INT           NOT NULL CHECK (Capacity > 0),
    Status      VARCHAR(20)   NOT NULL DEFAULT 'Available'
                CHECK (Status IN ('Available', 'In Use', 'Maintenance', 'Inactive')),
    Notes       NVARCHAR(200) NULL
);

-- 2.4 DRIVERS (Modul Fathi: VehicleAssignment.aspx)
CREATE TABLE dbo.Drivers (
    DriverId      INT IDENTITY(1,1) PRIMARY KEY,
    FullName      NVARCHAR(100) NOT NULL,
    Phone         NVARCHAR(30)  NULL,
    LicenseNumber VARCHAR(30)   NOT NULL UNIQUE,
    LicenseClass  VARCHAR(20)   NOT NULL DEFAULT 'D / PSV',
    Status        VARCHAR(20)   NOT NULL DEFAULT 'Active'
                  CHECK (Status IN ('Active', 'On Duty', 'On Leave', 'Inactive'))
);

-- 2.5 TRIPS (Modul Alif: Trips.aspx & Tugasan Fathi: VehicleAssignment.aspx)
CREATE TABLE dbo.Trips (
    TripCode      VARCHAR(15)   PRIMARY KEY,
    RouteCode     VARCHAR(10)   NOT NULL,
    TripDate      DATE          NOT NULL,
    DepartureTime TIME(0)       NOT NULL,
    ArrivalTime   TIME(0)       NOT NULL,
    DepartureBay  NVARCHAR(40)  NOT NULL DEFAULT N'Main Bay',
    VehicleId     INT           NULL,        -- NULL = Unassigned (pending fleet)
    DriverId      INT           NULL,        -- NULL = Driver not assigned
    Status        VARCHAR(20)   NOT NULL DEFAULT 'Scheduled'
                  CHECK (Status IN ('Scheduled', 'On Time', 'In Transit', 'Delayed', 'Completed', 'Cancelled')),
    Remarks       NVARCHAR(255) NULL,
    AssignedAt    DATETIME2     NULL,
    CONSTRAINT CK_Trips_Time CHECK (ArrivalTime > DepartureTime),
    CONSTRAINT FK_Trips_Routes   FOREIGN KEY (RouteCode) REFERENCES dbo.Routes(RouteCode),
    CONSTRAINT FK_Trips_Vehicles FOREIGN KEY (VehicleId) REFERENCES dbo.Vehicles(VehicleId),
    CONSTRAINT FK_Trips_Drivers  FOREIGN KEY (DriverId)  REFERENCES dbo.Drivers(DriverId)
);

-- 2.6 BOOKINGS (Modul Adam: Bookings.aspx)
CREATE TABLE dbo.Bookings (
    BookingId      VARCHAR(20)   PRIMARY KEY,
    TripCode       VARCHAR(15)   NOT NULL,
    UserId         INT           NULL,       -- NULL jika tempahan walk-in / dimasukkan koordinator
    BookedDate     DATE          NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    PassengerName  NVARCHAR(100) NOT NULL,
    PassengerEmail NVARCHAR(120) NOT NULL,
    PassengerPhone NVARCHAR(30)  NOT NULL DEFAULT '-',
    PassengerType  NVARCHAR(40)  NOT NULL DEFAULT 'Hotel Guest'
                   CHECK (PassengerType IN ('Hotel Guest', 'Conference Delegate', 'VIP Guest', 'Staff')),
    PickupStop     NVARCHAR(120) NOT NULL,
    SeatCount      INT           NOT NULL CHECK (SeatCount BETWEEN 1 AND 10),
    FarePerSeat    DECIMAL(10,2) NOT NULL DEFAULT 0.00 CHECK (FarePerSeat >= 0),
    TotalFare      AS (SeatCount * FarePerSeat) PERSISTED,
    Status         VARCHAR(20)   NOT NULL DEFAULT 'Pending'
                   CHECK (Status IN ('Pending', 'Confirmed', 'Boarded', 'Completed', 'Cancelled')),
    SpecialRequest NVARCHAR(255) NULL,
    CONSTRAINT FK_Bookings_Trips FOREIGN KEY (TripCode) REFERENCES dbo.Trips(TripCode),
    CONSTRAINT FK_Bookings_Users FOREIGN KEY (UserId)   REFERENCES dbo.Users(UserId)
);

-- Indeks asas untuk lajukan tapisan & carian
CREATE INDEX IX_Trips_TripDate    ON dbo.Trips(TripDate);
CREATE INDEX IX_Trips_RouteCode   ON dbo.Trips(RouteCode);
CREATE INDEX IX_Bookings_TripCode ON dbo.Bookings(TripCode);
CREATE INDEX IX_Bookings_Status   ON dbo.Bookings(Status);
GO

/* ============================================================================
   3. VIEW GABUNGAN (Sedia dipakai dalam Trips, VehicleAssignment & Bookings)
   ============================================================================ */
CREATE VIEW dbo.vw_TripDetails AS
SELECT
    t.TripCode,
    t.RouteCode,
    r.Origin + N' → ' + r.Destination AS RouteName,
    r.Fare AS RouteFare,
    t.TripDate,
    CONVERT(VARCHAR(5), t.DepartureTime, 108) AS DepartureTime,
    CONVERT(VARCHAR(5), t.ArrivalTime, 108)   AS ArrivalTime,
    t.DepartureBay,
    t.VehicleId,
    ISNULL(v.VehicleName, N'Unassigned') AS VehicleName,
    ISNULL(v.PlateNumber, '-')           AS PlateNumber,
    ISNULL(v.Capacity, 0)                AS TotalSeats,
    t.DriverId,
    ISNULL(d.FullName, N'Unassigned')    AS DriverName,
    ISNULL(b.BookedSeats, 0)             AS BookedSeats,
    t.Status,
    t.Remarks,
    t.AssignedAt
FROM dbo.Trips t
INNER JOIN dbo.Routes r   ON r.RouteCode = t.RouteCode
LEFT  JOIN dbo.Vehicles v ON v.VehicleId = t.VehicleId
LEFT  JOIN dbo.Drivers d  ON d.DriverId  = t.DriverId
LEFT  JOIN (
    SELECT TripCode, SUM(SeatCount) AS BookedSeats
    FROM dbo.Bookings
    WHERE Status <> 'Cancelled'
    GROUP BY TripCode
) b ON b.TripCode = t.TripCode;
GO

/* ============================================================================
   4. SEED DATA (Selari dengan data demo UI semasa)
   ----------------------------------------------------------------------------
   Kata laluan DEMO tempatan sahaja (disimpan sebagai SHA-256 + salt):
   - Admin       (admin@seriharmoni.com) : Admin123!
   - Coordinator (aziq / alif / adam)    : Staff123!
   - Passenger   (azlan / nurul / daniel): Guest123!
   ============================================================================ */

-- 4.1 Users
INSERT INTO dbo.Users (FullName, Email, Phone, PasswordSalt, PasswordHash, Role, PassengerType)
VALUES
(N'Fathi Muhammad',       N'admin@seriharmoni.com',  N'012-100 0001', 'salt_adm01', CONVERT(VARCHAR(64), HASHBYTES('SHA2_256', CAST('salt_adm01' + 'Admin123!' AS VARCHAR(200))), 2), 'Admin',       N'Staff'),
(N'Aziq Aiman',           N'aziq@seriharmoni.com',   N'012-100 0002', 'salt_crd01', CONVERT(VARCHAR(64), HASHBYTES('SHA2_256', CAST('salt_crd01' + 'Staff123!' AS VARCHAR(200))), 2), 'Coordinator', N'Staff'),
(N'Alif',                 N'alif@seriharmoni.com',   N'012-100 0003', 'salt_crd02', CONVERT(VARCHAR(64), HASHBYTES('SHA2_256', CAST('salt_crd02' + 'Staff123!' AS VARCHAR(200))), 2), 'Coordinator', N'Staff'),
(N'Adam',                 N'adam@seriharmoni.com',   N'012-100 0004', 'salt_crd03', CONVERT(VARCHAR(64), HASHBYTES('SHA2_256', CAST('salt_crd03' + 'Staff123!' AS VARCHAR(200))), 2), 'Coordinator', N'Staff'),
(N'Azlan Salleh',         N'azlan.salleh@email.com', N'012-345 6789', 'salt_pax01', CONVERT(VARCHAR(64), HASHBYTES('SHA2_256', CAST('salt_pax01' + 'Guest123!' AS VARCHAR(200))), 2), 'Passenger',   N'Conference Delegate'),
(N'Nurul Huda Ismail',    N'nurul.huda@globaltech.my', N'019-778 2310', 'salt_pax02', CONVERT(VARCHAR(64), HASHBYTES('SHA2_256', CAST('salt_pax02' + 'Guest123!' AS VARCHAR(200))), 2), 'Passenger', N'Conference Delegate'),
(N'Daniel Tan Wei Ming',  N'daniel.tan@email.com',   N'016-221 9045', 'salt_pax03', CONVERT(VARCHAR(64), HASHBYTES('SHA2_256', CAST('salt_pax03' + 'Guest123!' AS VARCHAR(200))), 2), 'Passenger',   N'Hotel Guest');

-- 4.2 Routes
INSERT INTO dbo.Routes (RouteCode, Origin, Destination, Category, Stops, DistanceKm, DurationMins, Frequency, OperatingHours, Fare, Status)
VALUES
('R-01', N'Main Lobby',      N'KL Sentral',        N'Commuter Link',    N'Main Lobby, East Wing Drop-Off, Bangsar South, KL Sentral', 18.5, 35, N'Every 30 mins', N'06:00 – 23:00',  0.00, 'Active'),
('R-02', N'Convention Hall', N'KLIA Terminal 1',   N'Airport Transfer', N'Convention Hall, VIP Porte-Cochère, KLIA Terminal 1',       54.0, 55, N'Every 60 mins', N'05:00 – 22:30', 25.00, 'Active'),
('R-03', N'Resort Wing',     N'City Centre',       N'City Shuttle',     N'Resort Wing, Main Lobby, Pavilion Gate, KLCC Park',         14.2, 30, N'Every 45 mins', N'08:00 – 22:00',  0.00, 'Active'),
('R-04', N'Main Lobby',      N'Golf Club',         N'Internal Resort',  N'Main Lobby, Clubhouse West, Driving Range, Golf Club',       4.6, 12, N'Every 20 mins', N'06:30 – 19:30',  0.00, 'Peak Only'),
('R-05', N'Convention Hall', N'Putrajaya Sentral', N'Commuter Link',    N'Convention Hall, Cyberjaya Hub, Putrajaya Sentral',         28.0, 40, N'Every 90 mins', N'07:00 – 20:00', 12.00, 'Maintenance');

-- 4.3 Vehicles
INSERT INTO dbo.Vehicles (PlateNumber, VehicleName, VehicleType, Capacity, Status, Notes)
VALUES
('WC 8821 K', N'Toyota HiAce 14-Seater',   N'Van',   14, 'In Use',      N'Assigned to morning commuter route'),
('VDT 4019',  N'Scania Touring 40-Seater', N'Coach', 40, 'Available',   N'Airport & conference group coach'),
('WQP 7732',  N'Hino RM2 32-Seater',       N'Bus',   32, 'In Use',      N'City shuttle loop'),
('VHG 5510',  N'Toyota Vellfire 7-Seater', N'MPV',    7, 'Available',   N'VIP hospitality transfers'),
('BPL 2198',  N'Nissan Urvan NV350',       N'Van',   14, 'Maintenance', N'Under brake inspection');

-- 4.4 Drivers
INSERT INTO dbo.Drivers (FullName, Phone, LicenseNumber, LicenseClass, Status)
VALUES
(N'Syahmi Hakim',   N'012-880 1101', 'PSV-1001', 'D / PSV', 'On Duty'),
(N'Hafiz Roslan',   N'019-880 1102', 'PSV-1002', 'E / PSV', 'Active'),
(N'Rizal Ahmad',    N'013-880 1103', 'PSV-1003', 'E / PSV', 'On Duty'),
(N'Zulhilmi Nasir', N'017-880 1104', 'PSV-1004', 'D / PSV', 'Active'),
(N'Farid Iskandar', N'011-880 1105', 'PSV-1005', 'D / PSV', 'Active');

-- 4.5 Trips (guna subquery supaya tak bergantung pada nombor Identity)
INSERT INTO dbo.Trips (TripCode, RouteCode, TripDate, DepartureTime, ArrivalTime, DepartureBay, VehicleId, DriverId, Status, Remarks, AssignedAt)
VALUES
('TRP-101', 'R-01', '2027-01-02', '08:30', '09:05', N'Bay A1',
    (SELECT VehicleId FROM dbo.Vehicles WHERE PlateNumber = 'WC 8821 K'),
    (SELECT DriverId  FROM dbo.Drivers  WHERE LicenseNumber = 'PSV-1001'),
    'In Transit', N'Morning commuter shuttle', SYSUTCDATETIME()),

('TRP-102', 'R-02', '2027-01-02', '10:00', '10:55', N'VIP Bay 1',
    (SELECT VehicleId FROM dbo.Vehicles WHERE PlateNumber = 'VDT 4019'),
    (SELECT DriverId  FROM dbo.Drivers  WHERE LicenseNumber = 'PSV-1002'),
    'Scheduled', N'International conference group', SYSUTCDATETIME()),

('TRP-103', 'R-03', '2027-01-02', '14:15', '14:45', N'Bay B2',
    (SELECT VehicleId FROM dbo.Vehicles WHERE PlateNumber = 'WQP 7732'),
    (SELECT DriverId  FROM dbo.Drivers  WHERE LicenseNumber = 'PSV-1003'),
    'On Time', N'Afternoon guest city loop', SYSUTCDATETIME()),

('TRP-104', 'R-04', '2027-01-03', '09:00', '09:12', N'Bay A2',
    (SELECT VehicleId FROM dbo.Vehicles WHERE PlateNumber = 'VHG 5510'),
    (SELECT DriverId  FROM dbo.Drivers  WHERE LicenseNumber = 'PSV-1004'),
    'Scheduled', N'VIP hospitality transfer', SYSUTCDATETIME()),

('TRP-105', 'R-01', '2027-01-03', '16:30', '17:05', N'Bay A1',
    (SELECT VehicleId FROM dbo.Vehicles WHERE PlateNumber = 'BPL 2198'),
    (SELECT DriverId  FROM dbo.Drivers  WHERE LicenseNumber = 'PSV-1005'),
    'Cancelled', N'Vehicle BPL 2198 under brake inspection', SYSUTCDATETIME()),

('TRP-106', 'R-02', '2027-01-02', '07:00', '07:55', N'VIP Bay 1',
    (SELECT VehicleId FROM dbo.Vehicles WHERE PlateNumber = 'VDT 4019'),
    (SELECT DriverId  FROM dbo.Drivers  WHERE LicenseNumber = 'PSV-1002'),
    'Completed', N'Early airport departure completed', SYSUTCDATETIME());

-- 4.6 Bookings
INSERT INTO dbo.Bookings (BookingId, TripCode, UserId, BookedDate, PassengerName, PassengerEmail, PassengerPhone, PassengerType, PickupStop, SeatCount, FarePerSeat, Status, SpecialRequest)
VALUES
('BK-2027-001', 'TRP-101', (SELECT UserId FROM dbo.Users WHERE Email = N'azlan.salleh@email.com'),
    '2027-01-01', N'Azlan Salleh', N'azlan.salleh@email.com', N'012-345 6789',
    N'Conference Delegate', N'Main Lobby', 1, 0.00, 'Boarded', N'Window seat preferred'),

('BK-2027-002', 'TRP-102', (SELECT UserId FROM dbo.Users WHERE Email = N'nurul.huda@globaltech.my'),
    '2027-01-01', N'Nurul Huda Ismail', N'nurul.huda@globaltech.my', N'019-778 2310',
    N'Conference Delegate', N'Convention Hall', 2, 25.00, 'Confirmed', N'3 checked suitcases'),

('BK-2027-003', 'TRP-103', (SELECT UserId FROM dbo.Users WHERE Email = N'daniel.tan@email.com'),
    '2027-01-02', N'Daniel Tan Wei Ming', N'daniel.tan@email.com', N'016-221 9045',
    N'Hotel Guest', N'Resort Wing', 3, 0.00, 'Pending', N'Travelling with stroller'),

('BK-2027-004', 'TRP-104', NULL,
    '2027-01-02', N'Kavitha Subramaniam', N'kavitha.s@seriharmoni.com', N'017-554 1189',
    N'VIP Guest', N'Main Lobby', 2, 0.00, 'Pending', N'2 golf bags'),

('BK-2027-005', 'TRP-106', NULL,
    '2027-01-01', N'Harith Zainal', N'harith.z@email.com', N'013-902 4412',
    N'Hotel Guest', N'VIP Porte-Cochère', 1, 25.00, 'Completed', NULL),

('BK-2027-006', 'TRP-105', NULL,
    '2027-01-02', N'Siti Aishah Rahman', N'aishah.r@email.com', N'011-230 8876',
    N'Staff', N'East Wing Drop-Off', 1, 0.00, 'Cancelled', N'Trip rescheduled due to fleet check');
GO

/* ============================================================================
   5. SEMAKAN RINGKAS SELEPAS JALANKAN SKRIP
   ============================================================================ */
SELECT * FROM dbo.vw_TripDetails ORDER BY TripDate, DepartureTime;
SELECT BookingId, TripCode, PassengerName, SeatCount, FarePerSeat, TotalFare, Status
FROM dbo.Bookings ORDER BY BookingId;
GO