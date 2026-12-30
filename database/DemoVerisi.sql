/*
  AVM Yönetim Sistemi - Demo verisi
  Tarihler, betiğin çalıştırıldığı güne göre hesaplanır. Var olan kayıtları silmez;
  tekrar çalıştırılırsa aynı kayıtları ikinci kez eklemez.
  Kullanım: SSMS'te AVMDB seçiliyken çalıştırın.
*/
SET NOCOUNT ON;
SET XACT_ABORT ON;

-- 0. Eski kurulumlar için: ciro bazlı kira sütunu
IF COL_LENGTH('dbo.Contracts', 'TurnoverRate') IS NULL
    ALTER TABLE dbo.Contracts ADD TurnoverRate decimal(5,2) NOT NULL CONSTRAINT DF_Contracts_TurnoverRate DEFAULT 0;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
BEGIN TRANSACTION;

DECLARE @today date = CAST(GETDATE() AS date);
DECLARE @thisMonth date = DATEFROMPARTS(YEAR(@today), MONTH(@today), 1);
DECLARE @lastMonth date = DATEADD(MONTH, -1, @thisMonth);

DECLARE @months TABLE (M date PRIMARY KEY);
INSERT INTO @months SELECT DATEADD(MONTH, -n, @thisMonth)
FROM (VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9),(10),(11)) v(n);

-- 1. Mağaza kodları ve kiralık iki boş mağaza
INSERT INTO Stores (StoreName, FloorNumber, SquareMeter, Category, IsActive, CreatedAt)
SELECT v.StoreName, v.FloorNumber, v.SquareMeter, N'Kiralık', 1, GETDATE()
FROM (VALUES (N'Boş Mağaza (Zemin)', 0, 180.0), (N'Boş Mağaza (2. Kat)', 2, 240.0)) v(StoreName, FloorNumber, SquareMeter)
WHERE NOT EXISTS (SELECT 1 FROM Stores s WHERE s.StoreName = v.StoreName);

UPDATE Stores
SET StoreCode = CASE FloorNumber WHEN 0 THEN N'Z' ELSE CAST(FloorNumber AS nvarchar(5)) END + N'-' + RIGHT(N'0' + CAST(StoreId AS nvarchar(5)), 2)
WHERE StoreCode IS NULL;

-- 2. Personel hesaplarının çalışan kayıtları (vardiya, görev ve izin bu kayda bağlıdır)
INSERT INTO Employees (UserId, StoreId, FullName, Position, Salary, Phone, Status, StartDate, ShiftStart, ShiftEnd, WorkedDays)
SELECT u.UserId, NULL, v.FullName, v.Position, v.Salary, u.Phone, N'Active', '2023-01-01', v.ShiftStart, v.ShiftEnd, 0
FROM (VALUES (N'guvenlik_sef', N'Hakan Çelik', N'Güvenlik Şefi', 38000.0, N'08:00', N'17:00'),
             (N'temizlik_sef', N'Elif Polat', N'Temizlik Şefi', 34000.0, N'07:00', N'16:00'))
     v(Username, FullName, Position, Salary, ShiftStart, ShiftEnd)
JOIN Users u ON u.Username = v.Username
WHERE NOT EXISTS (SELECT 1 FROM Employees e WHERE e.UserId = u.UserId);

-- 3. Süresi dolmuş sözleşmelerin yenilenmesi
INSERT INTO Contracts (TenantId, StartDate, EndDate, MonthlyRent, DepositAmount, PaymentDay)
SELECT t.TenantId, DATEADD(DAY, 1, c.EndDate), DATEADD(YEAR, 3, c.EndDate), c.MonthlyRent * 1.25, c.DepositAmount * 1.25, c.PaymentDay
FROM Tenants t
CROSS APPLY (SELECT TOP 1 * FROM Contracts x WHERE x.TenantId = t.TenantId ORDER BY x.EndDate DESC) c
WHERE t.Status = 1 AND c.EndDate < @today;

-- Mado'nun sözleşmesi ciro paylı: kira, sabit kira ile önceki ay cirosunun %6'sından büyük olanıdır
UPDATE c SET TurnoverRate = 6
FROM Contracts c
JOIN Tenants t ON t.TenantId = c.TenantId AND t.Status = 1
JOIN Stores s ON s.StoreId = t.StoreId AND s.StoreName = N'Mado'
WHERE c.TurnoverRate = 0 AND c.EndDate >= @today
  AND NOT EXISTS (SELECT 1 FROM Contracts x WHERE x.TurnoverRate > 0);

-- 4. Son 12 ayın kiraları. Mado ve Eczane'nin bu ayki kirası bilerek eksik:
--    "Bu Ayın Kiralarını Oluştur" düğmesi sunumda bunları oluşturur.
INSERT INTO Rents (ContractId, RentMonth, Amount, IsPaid, LateFee)
SELECT c.ContractId, m.M, c.MonthlyRent, 0, 0
FROM Contracts c
JOIN Tenants t ON t.TenantId = c.TenantId AND t.Status = 1
JOIN Stores s ON s.StoreId = t.StoreId
JOIN @months m ON c.StartDate <= m.M AND c.EndDate > m.M
WHERE NOT EXISTS (SELECT 1 FROM Rents r WHERE r.ContractId = c.ContractId AND r.RentMonth = m.M)
  AND NOT (m.M = @thisMonth AND s.StoreName IN (N'Mado', N'Eczane'));

-- 5. Ödemeler: Burger King iki aydır ödemedi, Boyner'in bu ayı bekliyor, Starbucks bu ay yarısını ödedi
INSERT INTO Payments (RentId, TenantId, Amount, PaymentType, Description, PaidAt)
SELECT r.RentId, t.TenantId,
       CASE WHEN s.StoreName = N'Starbucks' AND r.RentMonth = @thisMonth THEN r.Amount / 2 ELSE r.Amount END,
       CASE t.TenantId % 3 WHEN 0 THEN N'Kredi Kartı' ELSE N'Banka Havalesi' END,
       N'Kira ödemesi',
       CASE WHEN d.Due > @today THEN GETDATE() ELSE DATEADD(HOUR, 10, CAST(d.Due AS datetime)) END
FROM Rents r
JOIN Contracts c ON c.ContractId = r.ContractId
JOIN Tenants t ON t.TenantId = c.TenantId
JOIN Stores s ON s.StoreId = t.StoreId
CROSS APPLY (SELECT DATEADD(DAY, c.PaymentDay - 1, r.RentMonth) AS Due) d
WHERE r.RentMonth BETWEEN DATEADD(MONTH, -11, @thisMonth) AND @thisMonth
  AND NOT EXISTS (SELECT 1 FROM Payments p WHERE p.RentId = r.RentId)
  AND NOT (s.StoreName = N'Burger King' AND r.RentMonth >= @lastMonth)
  AND NOT (s.StoreName = N'Boyner' AND r.RentMonth = @thisMonth);

UPDATE r SET IsPaid = 1, PaidAt = p.LastPaid
FROM Rents r
JOIN (SELECT RentId, SUM(Amount) Total, MAX(PaidAt) LastPaid FROM Payments GROUP BY RentId) p ON p.RentId = r.RentId
WHERE r.IsPaid = 0 AND p.Total >= r.Amount + ISNULL(r.LateFee, 0);

-- 6. Son 6 ayın giderleri
INSERT INTO ExpenseCategories (CategoryName)
SELECT N'Bakım ve Onarım' WHERE NOT EXISTS (SELECT 1 FROM ExpenseCategories WHERE CategoryName LIKE N'%Bakım%');

INSERT INTO Expenses (ExpenseCategoryId, Amount, ExpenseDate, Description)
SELECT (SELECT TOP 1 ExpenseCategoryId FROM ExpenseCategories WHERE CategoryName LIKE v.Category),
       v.Amount + ABS(CHECKSUM(v.Description, m.M)) % 6000,
       CASE WHEN DATEADD(DAY, v.D, m.M) > @today THEN @today ELSE DATEADD(DAY, v.D, m.M) END,
       v.Description
FROM @months m
CROSS JOIN (VALUES (N'%Elektrik%', 62000.0, 4, N'Ortak alan elektrik faturası'),
                   (N'%Temizlik%', 28000.0, 9, N'Temizlik malzemesi ve hizmeti'),
                   (N'%Güvenlik%', 41000.0, 14, N'Güvenlik hizmeti'),
                   (N'%Bakım%', 19000.0, 19, N'Asansör ve yürüyen merdiven bakımı')) v(Category, Amount, D, Description)
WHERE m.M >= DATEADD(MONTH, -5, @thisMonth)
  AND NOT EXISTS (SELECT 1 FROM Expenses e WHERE e.Description = v.Description AND e.ExpenseDate >= m.M AND e.ExpenseDate < DATEADD(MONTH, 1, m.M));

-- 7. Dün dahil son 60 günün ciroları (bugün boş: mağaza müdürü sunumda girebilir)
INSERT INTO Turnovers (StoreId, Date, Amount, CreatedAt)
SELECT s.StoreId, d.D,
       ROUND((8000 + s.SquareMeter * 45) * (0.8 + (ABS(CHECKSUM(s.StoreId * 7919, d.D)) % 40) / 100.0)
             * CASE WHEN DATEDIFF(DAY, '19000101', d.D) % 7 >= 5 THEN 1.5 ELSE 1 END, 0),
       GETDATE()
FROM Stores s
JOIN Tenants t ON t.StoreId = s.StoreId AND t.Status = 1
CROSS JOIN (SELECT TOP 60 DATEADD(DAY, -ROW_NUMBER() OVER (ORDER BY (SELECT NULL)), @today) AS D FROM sys.all_objects) d
WHERE NOT EXISTS (SELECT 1 FROM Turnovers x WHERE x.StoreId = s.StoreId AND x.Date = d.D);

-- 8. AVM personelinin bugünden başlayan 7 günlük vardiyaları
INSERT INTO Shifts (EmployeeId, StartTime, EndTime, Location, Note)
SELECT e.EmployeeId, x.StartTime, DATEADD(HOUR, 9, x.StartTime),
       CASE WHEN e.Position LIKE N'Güvenlik%' THEN N'Ana Giriş' WHEN e.Position LIKE N'Temizlik%' THEN N'Yemek Katı'
            WHEN e.Position LIKE N'Teknik%' THEN N'Teknik Oda' ELSE N'Danışma Bankosu' END, NULL
FROM Employees e
CROSS JOIN (VALUES (0),(1),(2),(3),(4),(5),(6)) n(D)
CROSS APPLY (SELECT DATEADD(DAY, n.D, CAST(@today AS datetime)) + CAST(ISNULL(TRY_CAST(e.ShiftStart AS time), '09:00') AS datetime) AS StartTime) x
WHERE e.StoreId IS NULL AND e.Status = N'Active' AND (e.EmployeeId + n.D) % 7 <> 0
  AND NOT EXISTS (SELECT 1 FROM Shifts s WHERE s.EmployeeId = e.EmployeeId AND CAST(s.StartTime AS date) = CAST(x.StartTime AS date));

-- 9. Görevler
INSERT INTO Tasks (EmployeeId, Title, Description, IsCompleted, AssignedAt, CompletedAt)
SELECT e.EmployeeId, v.Title, v.Description, v.Done, DATEADD(DAY, -v.Ago, GETDATE()), CASE WHEN v.Done = 1 THEN DATEADD(DAY, 1 - v.Ago, GETDATE()) END
FROM (VALUES (N'Hakan Çelik', N'Gece devriye planını hazırla', N'Haftalık devriye çizelgesi', 0, 1),
             (N'Hakan Çelik', N'Kamera kayıtlarını kontrol et', N'Otopark B katı', 1, 4),
             (N'Elif Polat', N'Yemek katı genel temizliği', N'Kapanış sonrası yapılacak', 0, 1),
             (N'Attila İlhan', N'Klima filtrelerini değiştir', N'2. kat koridor', 0, 2)) v(FullName, Title, Description, Done, Ago)
JOIN Employees e ON e.FullName = v.FullName AND e.StoreId IS NULL
WHERE NOT EXISTS (SELECT 1 FROM Tasks t WHERE t.EmployeeId = e.EmployeeId AND t.Title = v.Title);

-- 10. İzin talepleri
INSERT INTO LeaveRequests (EmployeeId, StartDate, EndDate, LeaveType, Reason, Status, CreatedAt)
SELECT e.EmployeeId, DATEADD(DAY, v.S, @today), DATEADD(DAY, v.F, @today), v.LeaveType, v.Reason, N'Pending', GETDATE()
FROM (VALUES (N'Hakan Çelik', 10, 14, N'Yıllık İzin', N'Aile ziyareti'),
             (N'Orhan Veli', 5, 5, N'Mazeret', N'Resmi işlem'),
             (N'Seda Yalçın', 7, 9, N'Yıllık İzin', N'Şehir dışı seyahat')) v(FullName, S, F, LeaveType, Reason)
JOIN Employees e ON e.FullName = v.FullName
WHERE NOT EXISTS (SELECT 1 FROM LeaveRequests l WHERE l.EmployeeId = e.EmployeeId AND l.Reason = v.Reason);

-- 11. Teknik servis talepleri
INSERT INTO ServiceRequests (StoreId, RequestType, Description, Status, CreatedAt, ResolvedAt)
SELECT s.StoreId, v.RequestType, v.Description, v.Status, DATEADD(DAY, -v.Ago, GETDATE()), CASE WHEN v.Status = N'Resolved' THEN DATEADD(DAY, 1 - v.Ago, GETDATE()) END
FROM (VALUES (N'Zara', N'Elektrik', N'Deneme kabini aydınlatması arızalı', N'Pending', 1),
             (N'Teknosa', N'Güvenlik', N'Giriş alarm sensörü ötmüyor', N'Pending', 0),
             (N'Boyner', N'Mekanik', N'Yürüyen merdiven sesli çalışıyor', N'Resolved', 6)) v(StoreName, RequestType, Description, Status, Ago)
JOIN Stores s ON s.StoreName = v.StoreName
WHERE NOT EXISTS (SELECT 1 FROM ServiceRequests r WHERE r.StoreId = s.StoreId AND r.Description = v.Description);

-- 12. Duyurular ve mesajlar
INSERT INTO Announcements (Title, Content, CreatedDate, IsActive)
SELECT v.Title, v.Content, GETDATE(), 1
FROM (VALUES (N'Yılbaşı çalışma saatleri', N'31 Aralık günü AVM 20:00''de kapanacaktır.'),
             (N'Yangın tatbikatı', N'Ayın ikinci salı günü saat 09:00''da tatbikat yapılacaktır.')) v(Title, Content)
WHERE NOT EXISTS (SELECT 1 FROM Announcements a WHERE a.Title = v.Title);

INSERT INTO Messages (SenderId, ReceiverId, Content, SentDate, IsRead)
SELECT a.UserId, u.UserId, v.Content, GETDATE(), 0
FROM (VALUES (N'guvenlik_sef', N'Yılbaşı gecesi için ek güvenlik planını iletir misiniz?'),
             (N'temizlik_sef', N'Yemek katı için ek personel planlandı.')) v(Username, Content)
JOIN Users u ON u.Username = v.Username
JOIN Users a ON a.Username = N'admin'
WHERE NOT EXISTS (SELECT 1 FROM Messages m WHERE m.ReceiverId = u.UserId AND m.Content = v.Content);

COMMIT TRANSACTION;
PRINT N'Demo verisi hazır.';
