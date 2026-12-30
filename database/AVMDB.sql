/*
  AVM Yonetim Sistemi - tam veritabani kurulumu (20 tablo, iliskiler ve ornek veriler)
  Kullanim: SSMS'te acip calistirin. AVMDB zaten doluysa hicbir sey degistirmez.
  Sunum gunu tarihleri guncellemek icin ardindan DemoVerisi.sql calistirilabilir.
*/
IF DB_ID(N'AVMDB') IS NULL
    CREATE DATABASE [AVMDB] COLLATE Turkish_CI_AS;
GO
USE [AVMDB];
GO
IF OBJECT_ID(N'dbo.Users') IS NOT NULL
BEGIN
    RAISERROR(N'AVMDB zaten kurulu. Betik durduruldu.', 16, 1);
    SET NOEXEC ON;
END
GO
SET NOCOUNT ON;
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Announcements](
	[AnnouncementId] [int] IDENTITY(1,1) NOT NULL,
	[Title] [nvarchar](100) NOT NULL,
	[Content] [nvarchar](max) NOT NULL,
	[CreatedDate] [datetime] NOT NULL,
	[IsActive] [bit] NOT NULL,
 CONSTRAINT [PK_Announcements] PRIMARY KEY CLUSTERED 
(
	[AnnouncementId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON)
)

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[CommonExpenses](
	[CommonExpenseId] [int] IDENTITY(1,1) NOT NULL,
	[ExpenseId] [int] NOT NULL,
	[TenantId] [int] NOT NULL,
	[ShareAmount] [decimal](12, 2) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[CommonExpenseId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON)
)

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Contracts](
	[ContractId] [int] IDENTITY(1,1) NOT NULL,
	[TenantId] [int] NOT NULL,
	[StartDate] [date] NOT NULL,
	[EndDate] [date] NOT NULL,
	[MonthlyRent] [decimal](12, 2) NOT NULL,
	[DepositAmount] [decimal](12, 2) NULL,
	[PaymentDay] [int] NOT NULL,
	[FilePath] [nvarchar](max) NULL,
	[TurnoverRate] [decimal](5, 2) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[ContractId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON)
)

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Employees](
	[EmployeeId] [int] IDENTITY(1,1) NOT NULL,
	[FullName] [nvarchar](100) NULL,
	[Position] [nvarchar](100) NULL,
	[Salary] [decimal](12, 2) NULL,
	[Phone] [nvarchar](20) NULL,
	[Status] [nvarchar](20) NULL,
	[UserId] [int] NULL,
	[StoreId] [int] NULL,
	[StartDate] [datetime] NULL,
	[ShiftStart] [nvarchar](10) NULL,
	[ShiftEnd] [nvarchar](10) NULL,
	[WorkedDays] [int] NULL,
PRIMARY KEY CLUSTERED 
(
	[EmployeeId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON)
)

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ExpenseCategories](
	[ExpenseCategoryId] [int] IDENTITY(1,1) NOT NULL,
	[CategoryName] [nvarchar](100) NOT NULL,
 CONSTRAINT [PK_ExpenseCategories] PRIMARY KEY CLUSTERED 
(
	[ExpenseCategoryId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON)
)

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Expenses](
	[ExpenseId] [int] IDENTITY(1,1) NOT NULL,
	[ExpenseCategoryId] [int] NOT NULL,
	[Amount] [decimal](18, 2) NOT NULL,
	[ExpenseDate] [datetime] NOT NULL,
	[Description] [nvarchar](500) NULL,
 CONSTRAINT [PK_Expenses] PRIMARY KEY CLUSTERED 
(
	[ExpenseId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON)
)

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[LeaveRequests](
	[LeaveId] [int] IDENTITY(1,1) NOT NULL,
	[EmployeeId] [int] NOT NULL,
	[StartDate] [date] NOT NULL,
	[EndDate] [date] NOT NULL,
	[LeaveType] [nvarchar](50) NOT NULL,
	[Reason] [nvarchar](200) NULL,
	[Status] [nvarchar](20) NULL,
	[CreatedAt] [datetime] NULL,
	[RejectionReason] [nvarchar](200) NULL,
PRIMARY KEY CLUSTERED 
(
	[LeaveId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON)
)

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Messages](
	[MessageId] [int] IDENTITY(1,1) NOT NULL,
	[SenderId] [int] NOT NULL,
	[ReceiverId] [int] NOT NULL,
	[Content] [nvarchar](max) NOT NULL,
	[SentDate] [datetime] NOT NULL,
	[IsRead] [bit] NOT NULL,
 CONSTRAINT [PK_Messages] PRIMARY KEY CLUSTERED 
(
	[MessageId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON)
)

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Payments](
	[PaymentId] [int] IDENTITY(1,1) NOT NULL,
	[RentId] [int] NULL,
	[TenantId] [int] NOT NULL,
	[Amount] [decimal](12, 2) NOT NULL,
	[PaymentType] [nvarchar](20) NULL,
	[Description] [nvarchar](200) NULL,
	[PaidAt] [datetime] NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[PaymentId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON)
)

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Rents](
	[RentId] [int] IDENTITY(1,1) NOT NULL,
	[ContractId] [int] NOT NULL,
	[RentMonth] [date] NOT NULL,
	[Amount] [decimal](12, 2) NOT NULL,
	[IsPaid] [bit] NULL,
	[PaidAt] [datetime] NULL,
	[LateFee] [decimal](12, 2) NULL,
PRIMARY KEY CLUSTERED 
(
	[RentId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON)
)

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Roles](
	[RoleId] [int] IDENTITY(1,1) NOT NULL,
	[RoleName] [nvarchar](50) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[RoleId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON)
)

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ServiceRequests](
	[RequestId] [int] IDENTITY(1,1) NOT NULL,
	[StoreId] [int] NOT NULL,
	[RequestType] [nvarchar](50) NOT NULL,
	[Description] [nvarchar](500) NOT NULL,
	[Status] [nvarchar](20) NULL,
	[CreatedAt] [datetime] NULL,
	[ResolvedAt] [datetime] NULL,
PRIMARY KEY CLUSTERED 
(
	[RequestId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON)
)

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Shifts](
	[ShiftId] [int] IDENTITY(1,1) NOT NULL,
	[EmployeeId] [int] NOT NULL,
	[StartTime] [datetime] NOT NULL,
	[EndTime] [datetime] NOT NULL,
	[Location] [nvarchar](100) NULL,
	[Note] [nvarchar](200) NULL,
PRIMARY KEY CLUSTERED 
(
	[ShiftId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON)
)

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[StoreEmployees](
	[StoreEmployeeId] [int] IDENTITY(1,1) NOT NULL,
	[StoreId] [int] NOT NULL,
	[FullName] [nvarchar](100) NOT NULL,
	[Position] [nvarchar](50) NULL,
	[Phone] [nvarchar](20) NULL,
	[IsActive] [bit] NULL,
PRIMARY KEY CLUSTERED 
(
	[StoreEmployeeId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON)
)

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Stores](
	[StoreId] [int] IDENTITY(1,1) NOT NULL,
	[StoreName] [nvarchar](100) NOT NULL,
	[FloorNumber] [int] NOT NULL,
	[SquareMeter] [decimal](10, 2) NOT NULL,
	[Category] [nvarchar](50) NULL,
	[IsActive] [bit] NOT NULL,
	[CreatedAt] [datetime] NOT NULL,
	[UpdatedAt] [datetime] NULL,
	[StoreCode] [nvarchar](20) NULL,
	[LogoPath] [nvarchar](250) NULL,
	[Description] [nvarchar](500) NULL,
PRIMARY KEY CLUSTERED 
(
	[StoreId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON)
)

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Tasks](
	[TaskId] [int] IDENTITY(1,1) NOT NULL,
	[EmployeeId] [int] NOT NULL,
	[Title] [nvarchar](100) NOT NULL,
	[Description] [nvarchar](500) NULL,
	[IsCompleted] [bit] NULL,
	[AssignedAt] [datetime] NULL,
	[CompletedAt] [datetime] NULL,
PRIMARY KEY CLUSTERED 
(
	[TaskId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON)
)

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Tenants](
	[TenantId] [int] IDENTITY(1,1) NOT NULL,
	[StoreId] [int] NULL,
	[UserId] [int] NULL,
	[CompanyName] [nvarchar](150) NULL,
	[ContactName] [nvarchar](100) NULL,
	[ContactPhone] [nvarchar](20) NULL,
	[Status] [bit] NOT NULL,
	[TaxNumber] [nvarchar](50) NULL,
	[TaxOffice] [nvarchar](100) NULL,
	[Email] [nvarchar](150) NULL,
PRIMARY KEY CLUSTERED 
(
	[TenantId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON)
)

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Tickets](
	[TicketId] [int] IDENTITY(1,1) NOT NULL,
	[TenantId] [int] NOT NULL,
	[Title] [nvarchar](200) NULL,
	[Description] [nvarchar](max) NULL,
	[Status] [nvarchar](20) NULL,
	[CreatedAt] [datetime] NULL,
	[ClosedAt] [datetime] NULL,
PRIMARY KEY CLUSTERED 
(
	[TicketId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON)
)

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Turnovers](
	[TurnoverId] [int] IDENTITY(1,1) NOT NULL,
	[StoreId] [int] NOT NULL,
	[Date] [date] NOT NULL,
	[Amount] [decimal](18, 2) NOT NULL,
	[CreatedAt] [datetime] NULL,
PRIMARY KEY CLUSTERED 
(
	[TurnoverId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON)
)

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Users](
	[UserId] [int] IDENTITY(1,1) NOT NULL,
	[RoleId] [int] NOT NULL,
	[FullName] [nvarchar](100) NOT NULL,
	[Username] [nvarchar](50) NOT NULL,
	[PasswordHash] [nvarchar](200) NOT NULL,
	[Email] [nvarchar](120) NULL,
	[Phone] [nvarchar](20) NULL,
	[IsActive] [bit] NOT NULL,
	[CreatedAt] [datetime] NOT NULL,
	[StoreId] [int] NULL,
PRIMARY KEY CLUSTERED 
(
	[UserId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON)
)

GO
SET IDENTITY_INSERT [dbo].[Announcements] ON 

INSERT [dbo].[Announcements] ([AnnouncementId], [Title], [Content], [CreatedDate], [IsActive]) VALUES (2, N'test', N'test', CAST(N'2026-01-09T12:01:17.953' AS DateTime), 0)
INSERT [dbo].[Announcements] ([AnnouncementId], [Title], [Content], [CreatedDate], [IsActive]) VALUES (1001, N'Yılbaşı çalışma saatleri', N'31 Aralık günü AVM 20:00''de kapanacaktır.', CAST(N'2026-12-30T18:47:37.347' AS DateTime), 1)
INSERT [dbo].[Announcements] ([AnnouncementId], [Title], [Content], [CreatedDate], [IsActive]) VALUES (1002, N'Yangın tatbikatı', N'Ayın ikinci salı günü saat 09:00''da tatbikat yapılacaktır.', CAST(N'2026-12-30T18:47:37.347' AS DateTime), 1)
SET IDENTITY_INSERT [dbo].[Announcements] OFF
SET IDENTITY_INSERT [dbo].[Contracts] ON 

INSERT [dbo].[Contracts] ([ContractId], [TenantId], [StartDate], [EndDate], [MonthlyRent], [DepositAmount], [PaymentDay], [FilePath], [TurnoverRate]) VALUES (1, 1, CAST(N'2024-01-01' AS Date), CAST(N'2029-01-01' AS Date), CAST(50000.00 AS Decimal(12, 2)), CAST(100000.00 AS Decimal(12, 2)), 1, NULL, CAST(0.00 AS Decimal(5, 2)))
INSERT [dbo].[Contracts] ([ContractId], [TenantId], [StartDate], [EndDate], [MonthlyRent], [DepositAmount], [PaymentDay], [FilePath], [TurnoverRate]) VALUES (2, 2, CAST(N'2024-01-01' AS Date), CAST(N'2029-01-01' AS Date), CAST(90000.00 AS Decimal(12, 2)), CAST(180000.00 AS Decimal(12, 2)), 1, NULL, CAST(0.00 AS Decimal(5, 2)))
INSERT [dbo].[Contracts] ([ContractId], [TenantId], [StartDate], [EndDate], [MonthlyRent], [DepositAmount], [PaymentDay], [FilePath], [TurnoverRate]) VALUES (3, 3, CAST(N'2024-01-01' AS Date), CAST(N'2029-01-01' AS Date), CAST(75000.00 AS Decimal(12, 2)), CAST(150000.00 AS Decimal(12, 2)), 1, NULL, CAST(0.00 AS Decimal(5, 2)))
INSERT [dbo].[Contracts] ([ContractId], [TenantId], [StartDate], [EndDate], [MonthlyRent], [DepositAmount], [PaymentDay], [FilePath], [TurnoverRate]) VALUES (4, 4, CAST(N'2023-06-01' AS Date), CAST(N'2028-06-01' AS Date), CAST(120000.00 AS Decimal(12, 2)), CAST(240000.00 AS Decimal(12, 2)), 5, NULL, CAST(0.00 AS Decimal(5, 2)))
INSERT [dbo].[Contracts] ([ContractId], [TenantId], [StartDate], [EndDate], [MonthlyRent], [DepositAmount], [PaymentDay], [FilePath], [TurnoverRate]) VALUES (5, 5, CAST(N'2024-03-01' AS Date), CAST(N'2027-03-01' AS Date), CAST(40000.00 AS Decimal(12, 2)), CAST(80000.00 AS Decimal(12, 2)), 1, NULL, CAST(0.00 AS Decimal(5, 2)))
INSERT [dbo].[Contracts] ([ContractId], [TenantId], [StartDate], [EndDate], [MonthlyRent], [DepositAmount], [PaymentDay], [FilePath], [TurnoverRate]) VALUES (6, 6, CAST(N'2024-01-01' AS Date), CAST(N'2029-01-01' AS Date), CAST(110000.00 AS Decimal(12, 2)), CAST(220000.00 AS Decimal(12, 2)), 5, NULL, CAST(0.00 AS Decimal(5, 2)))
INSERT [dbo].[Contracts] ([ContractId], [TenantId], [StartDate], [EndDate], [MonthlyRent], [DepositAmount], [PaymentDay], [FilePath], [TurnoverRate]) VALUES (7, 7, CAST(N'2024-01-01' AS Date), CAST(N'2026-01-01' AS Date), CAST(30000.00 AS Decimal(12, 2)), CAST(60000.00 AS Decimal(12, 2)), 1, NULL, CAST(0.00 AS Decimal(5, 2)))
INSERT [dbo].[Contracts] ([ContractId], [TenantId], [StartDate], [EndDate], [MonthlyRent], [DepositAmount], [PaymentDay], [FilePath], [TurnoverRate]) VALUES (8, 8, CAST(N'2024-01-01' AS Date), CAST(N'2026-01-01' AS Date), CAST(25000.00 AS Decimal(12, 2)), CAST(50000.00 AS Decimal(12, 2)), 5, NULL, CAST(0.00 AS Decimal(5, 2)))
INSERT [dbo].[Contracts] ([ContractId], [TenantId], [StartDate], [EndDate], [MonthlyRent], [DepositAmount], [PaymentDay], [FilePath], [TurnoverRate]) VALUES (9, 9, CAST(N'2024-01-01' AS Date), CAST(N'2026-01-01' AS Date), CAST(20000.00 AS Decimal(12, 2)), CAST(40000.00 AS Decimal(12, 2)), 1, NULL, CAST(0.00 AS Decimal(5, 2)))
INSERT [dbo].[Contracts] ([ContractId], [TenantId], [StartDate], [EndDate], [MonthlyRent], [DepositAmount], [PaymentDay], [FilePath], [TurnoverRate]) VALUES (10, 10, CAST(N'2023-01-01' AS Date), CAST(N'2030-01-01' AS Date), CAST(10000.00 AS Decimal(12, 2)), CAST(20000.00 AS Decimal(12, 2)), 1, NULL, CAST(0.00 AS Decimal(5, 2)))
INSERT [dbo].[Contracts] ([ContractId], [TenantId], [StartDate], [EndDate], [MonthlyRent], [DepositAmount], [PaymentDay], [FilePath], [TurnoverRate]) VALUES (1001, 7, CAST(N'2026-01-02' AS Date), CAST(N'2029-01-01' AS Date), CAST(37500.00 AS Decimal(12, 2)), CAST(75000.00 AS Decimal(12, 2)), 1, NULL, CAST(0.00 AS Decimal(5, 2)))
INSERT [dbo].[Contracts] ([ContractId], [TenantId], [StartDate], [EndDate], [MonthlyRent], [DepositAmount], [PaymentDay], [FilePath], [TurnoverRate]) VALUES (1002, 8, CAST(N'2026-01-02' AS Date), CAST(N'2029-01-01' AS Date), CAST(31250.00 AS Decimal(12, 2)), CAST(62500.00 AS Decimal(12, 2)), 5, NULL, CAST(6.00 AS Decimal(5, 2)))
INSERT [dbo].[Contracts] ([ContractId], [TenantId], [StartDate], [EndDate], [MonthlyRent], [DepositAmount], [PaymentDay], [FilePath], [TurnoverRate]) VALUES (1003, 9, CAST(N'2026-01-02' AS Date), CAST(N'2029-01-01' AS Date), CAST(25000.00 AS Decimal(12, 2)), CAST(50000.00 AS Decimal(12, 2)), 1, NULL, CAST(0.00 AS Decimal(5, 2)))
SET IDENTITY_INSERT [dbo].[Contracts] OFF
SET IDENTITY_INSERT [dbo].[Employees] ON 

INSERT [dbo].[Employees] ([EmployeeId], [FullName], [Position], [Salary], [Phone], [Status], [UserId], [StoreId], [StartDate], [ShiftStart], [ShiftEnd], [WorkedDays]) VALUES (1, N'Burak Aslan', N'Satış Danışmanı', CAST(22000.00 AS Decimal(12, 2)), N'5321000001', N'Active', NULL, 1, CAST(N'2024-05-01T00:00:00.000' AS DateTime), N'09:00', N'18:00', 0)
INSERT [dbo].[Employees] ([EmployeeId], [FullName], [Position], [Salary], [Phone], [Status], [UserId], [StoreId], [StartDate], [ShiftStart], [ShiftEnd], [WorkedDays]) VALUES (2, N'Seda Yalçın', N'Kasa Sorumlusu', CAST(24000.00 AS Decimal(12, 2)), N'5321000002', N'Active', NULL, 1, CAST(N'2024-06-01T00:00:00.000' AS DateTime), N'10:00', N'19:00', 0)
INSERT [dbo].[Employees] ([EmployeeId], [FullName], [Position], [Salary], [Phone], [Status], [UserId], [StoreId], [StartDate], [ShiftStart], [ShiftEnd], [WorkedDays]) VALUES (3, N'Caner Erkin', N'Reyon Görevlisi', CAST(20000.00 AS Decimal(12, 2)), N'5321000011', N'Active', NULL, 2, CAST(N'2024-02-01T00:00:00.000' AS DateTime), N'09:00', N'18:00', 0)
INSERT [dbo].[Employees] ([EmployeeId], [FullName], [Position], [Salary], [Phone], [Status], [UserId], [StoreId], [StartDate], [ShiftStart], [ShiftEnd], [WorkedDays]) VALUES (4, N'Gökhan Gönül', N'Depo Sorumlusu', CAST(21000.00 AS Decimal(12, 2)), N'5321000012', N'Active', NULL, 2, CAST(N'2024-03-01T00:00:00.000' AS DateTime), N'08:00', N'17:00', 0)
INSERT [dbo].[Employees] ([EmployeeId], [FullName], [Position], [Salary], [Phone], [Status], [UserId], [StoreId], [StartDate], [ShiftStart], [ShiftEnd], [WorkedDays]) VALUES (5, N'Volkan Demirel', N'Mağaza Şefi', CAST(30000.00 AS Decimal(12, 2)), N'5321000013', N'Active', NULL, 2, CAST(N'2023-01-01T00:00:00.000' AS DateTime), N'09:00', N'18:00', 0)
INSERT [dbo].[Employees] ([EmployeeId], [FullName], [Position], [Salary], [Phone], [Status], [UserId], [StoreId], [StartDate], [ShiftStart], [ShiftEnd], [WorkedDays]) VALUES (6, N'Hadise Açıkgöz', N'Satış Temsilcisi', CAST(25000.00 AS Decimal(12, 2)), N'5321000021', N'Active', NULL, 3, CAST(N'2024-01-10T00:00:00.000' AS DateTime), N'12:00', N'21:00', 0)
INSERT [dbo].[Employees] ([EmployeeId], [FullName], [Position], [Salary], [Phone], [Status], [UserId], [StoreId], [StartDate], [ShiftStart], [ShiftEnd], [WorkedDays]) VALUES (7, N'Murat Boz', N'Kasiyer', CAST(24000.00 AS Decimal(12, 2)), N'5321000022', N'Active', NULL, 3, CAST(N'2024-02-15T00:00:00.000' AS DateTime), N'10:00', N'19:00', 0)
INSERT [dbo].[Employees] ([EmployeeId], [FullName], [Position], [Salary], [Phone], [Status], [UserId], [StoreId], [StartDate], [ShiftStart], [ShiftEnd], [WorkedDays]) VALUES (8, N'Beyazıt Öztürk', N'Departman Müdürü', CAST(35000.00 AS Decimal(12, 2)), N'5321000031', N'Active', NULL, 4, CAST(N'2023-05-20T00:00:00.000' AS DateTime), N'09:00', N'18:00', 0)
INSERT [dbo].[Employees] ([EmployeeId], [FullName], [Position], [Salary], [Phone], [Status], [UserId], [StoreId], [StartDate], [ShiftStart], [ShiftEnd], [WorkedDays]) VALUES (9, N'Seda Sayan', N'Satış Danışmanı', CAST(23000.00 AS Decimal(12, 2)), N'5321000032', N'Active', NULL, 4, CAST(N'2024-04-01T00:00:00.000' AS DateTime), N'10:00', N'19:00', 0)
INSERT [dbo].[Employees] ([EmployeeId], [FullName], [Position], [Salary], [Phone], [Status], [UserId], [StoreId], [StartDate], [ShiftStart], [ShiftEnd], [WorkedDays]) VALUES (10, N'Acun Ilıcalı', N'Müşteri Hizmetleri', CAST(22000.00 AS Decimal(12, 2)), N'5321000033', N'Active', NULL, 4, CAST(N'2024-05-01T00:00:00.000' AS DateTime), N'09:00', N'18:00', 0)
INSERT [dbo].[Employees] ([EmployeeId], [FullName], [Position], [Salary], [Phone], [Status], [UserId], [StoreId], [StartDate], [ShiftStart], [ShiftEnd], [WorkedDays]) VALUES (11, N'Cem Yılmaz', N'Teknik Servis', CAST(28000.00 AS Decimal(12, 2)), N'5321000041', N'Active', NULL, 5, CAST(N'2023-08-01T00:00:00.000' AS DateTime), N'09:00', N'18:00', 0)
INSERT [dbo].[Employees] ([EmployeeId], [FullName], [Position], [Salary], [Phone], [Status], [UserId], [StoreId], [StartDate], [ShiftStart], [ShiftEnd], [WorkedDays]) VALUES (12, N'Şahan Gökbakar', N'Satış Danışmanı', CAST(23000.00 AS Decimal(12, 2)), N'5321000042', N'Active', NULL, 5, CAST(N'2024-01-01T00:00:00.000' AS DateTime), N'10:00', N'19:00', 0)
INSERT [dbo].[Employees] ([EmployeeId], [FullName], [Position], [Salary], [Phone], [Status], [UserId], [StoreId], [StartDate], [ShiftStart], [ShiftEnd], [WorkedDays]) VALUES (13, N'Ata Demirer', N'Reyon Sorumlusu', CAST(22000.00 AS Decimal(12, 2)), N'5321000051', N'Active', NULL, 6, CAST(N'2024-03-10T00:00:00.000' AS DateTime), N'11:00', N'20:00', 0)
INSERT [dbo].[Employees] ([EmployeeId], [FullName], [Position], [Salary], [Phone], [Status], [UserId], [StoreId], [StartDate], [ShiftStart], [ShiftEnd], [WorkedDays]) VALUES (14, N'Demet Akbağ', N'Kasiyer', CAST(23000.00 AS Decimal(12, 2)), N'5321000052', N'Active', NULL, 6, CAST(N'2024-04-15T00:00:00.000' AS DateTime), N'12:00', N'21:00', 0)
INSERT [dbo].[Employees] ([EmployeeId], [FullName], [Position], [Salary], [Phone], [Status], [UserId], [StoreId], [StartDate], [ShiftStart], [ShiftEnd], [WorkedDays]) VALUES (15, N'Mert Demir', N'Barista', CAST(21000.00 AS Decimal(12, 2)), N'5321000003', N'Active', NULL, 7, CAST(N'2024-08-01T00:00:00.000' AS DateTime), N'08:00', N'16:00', 0)
INSERT [dbo].[Employees] ([EmployeeId], [FullName], [Position], [Salary], [Phone], [Status], [UserId], [StoreId], [StartDate], [ShiftStart], [ShiftEnd], [WorkedDays]) VALUES (16, N'Aylin Koç', N'Barista', CAST(21000.00 AS Decimal(12, 2)), N'5321000004', N'Active', NULL, 7, CAST(N'2024-08-15T00:00:00.000' AS DateTime), N'14:00', N'22:00', 0)
INSERT [dbo].[Employees] ([EmployeeId], [FullName], [Position], [Salary], [Phone], [Status], [UserId], [StoreId], [StartDate], [ShiftStart], [ShiftEnd], [WorkedDays]) VALUES (17, N'Gülse Birsel', N'Garson', CAST(20000.00 AS Decimal(12, 2)), N'5321000071', N'Active', NULL, 8, CAST(N'2024-05-01T00:00:00.000' AS DateTime), N'08:00', N'17:00', 0)
INSERT [dbo].[Employees] ([EmployeeId], [FullName], [Position], [Salary], [Phone], [Status], [UserId], [StoreId], [StartDate], [ShiftStart], [ShiftEnd], [WorkedDays]) VALUES (18, N'Engin Günaydın', N'Mutfak Şefi', CAST(30000.00 AS Decimal(12, 2)), N'5321000072', N'Active', NULL, 8, CAST(N'2023-10-01T00:00:00.000' AS DateTime), N'07:00', N'16:00', 0)
INSERT [dbo].[Employees] ([EmployeeId], [FullName], [Position], [Salary], [Phone], [Status], [UserId], [StoreId], [StartDate], [ShiftStart], [ShiftEnd], [WorkedDays]) VALUES (19, N'Binnur Kaya', N'Kasiyer', CAST(19000.00 AS Decimal(12, 2)), N'5321000081', N'Active', NULL, 9, CAST(N'2024-06-01T00:00:00.000' AS DateTime), N'11:00', N'20:00', 0)
INSERT [dbo].[Employees] ([EmployeeId], [FullName], [Position], [Salary], [Phone], [Status], [UserId], [StoreId], [StartDate], [ShiftStart], [ShiftEnd], [WorkedDays]) VALUES (20, N'Olgun Şimşek', N'Mutfak Personeli', CAST(19000.00 AS Decimal(12, 2)), N'5321000082', N'Active', NULL, 9, CAST(N'2024-06-15T00:00:00.000' AS DateTime), N'10:00', N'19:00', 0)
INSERT [dbo].[Employees] ([EmployeeId], [FullName], [Position], [Salary], [Phone], [Status], [UserId], [StoreId], [StartDate], [ShiftStart], [ShiftEnd], [WorkedDays]) VALUES (21, N'Haluk Bilginer', N'Eczacı Kalfası', CAST(25000.00 AS Decimal(12, 2)), N'5321000091', N'Active', NULL, 10, CAST(N'2023-01-01T00:00:00.000' AS DateTime), N'09:00', N'18:00', 0)
INSERT [dbo].[Employees] ([EmployeeId], [FullName], [Position], [Salary], [Phone], [Status], [UserId], [StoreId], [StartDate], [ShiftStart], [ShiftEnd], [WorkedDays]) VALUES (22, N'Cemal Süreya', N'Güvenlik Görevlisi', CAST(25000.00 AS Decimal(12, 2)), N'5329990001', N'Active', NULL, NULL, CAST(N'2023-01-01T00:00:00.000' AS DateTime), N'08:00', N'20:00', 0)
INSERT [dbo].[Employees] ([EmployeeId], [FullName], [Position], [Salary], [Phone], [Status], [UserId], [StoreId], [StartDate], [ShiftStart], [ShiftEnd], [WorkedDays]) VALUES (23, N'Orhan Veli', N'Temizlik Personeli', CAST(19000.00 AS Decimal(12, 2)), N'5329990003', N'Active', NULL, NULL, CAST(N'2023-02-01T00:00:00.000' AS DateTime), N'07:00', N'19:00', 0)
INSERT [dbo].[Employees] ([EmployeeId], [FullName], [Position], [Salary], [Phone], [Status], [UserId], [StoreId], [StartDate], [ShiftStart], [ShiftEnd], [WorkedDays]) VALUES (24, N'Attila İlhan', N'Teknik Personel', CAST(28000.00 AS Decimal(12, 2)), N'5329990005', N'Active', NULL, NULL, CAST(N'2023-03-01T00:00:00.000' AS DateTime), N'08:00', N'17:00', 0)
INSERT [dbo].[Employees] ([EmployeeId], [FullName], [Position], [Salary], [Phone], [Status], [UserId], [StoreId], [StartDate], [ShiftStart], [ShiftEnd], [WorkedDays]) VALUES (25, N'Turgut Uyar', N'Danışma', CAST(22000.00 AS Decimal(12, 2)), N'5329990006', N'Active', NULL, NULL, CAST(N'2024-01-01T00:00:00.000' AS DateTime), N'10:00', N'19:00', 0)
INSERT [dbo].[Employees] ([EmployeeId], [FullName], [Position], [Salary], [Phone], [Status], [UserId], [StoreId], [StartDate], [ShiftStart], [ShiftEnd], [WorkedDays]) VALUES (1001, N'Hakan Çelik', N'Güvenlik Şefi', CAST(38000.00 AS Decimal(12, 2)), N'5558887777', N'Active', 12, NULL, CAST(N'2023-01-01T00:00:00.000' AS DateTime), N'08:00', N'17:00', 0)
INSERT [dbo].[Employees] ([EmployeeId], [FullName], [Position], [Salary], [Phone], [Status], [UserId], [StoreId], [StartDate], [ShiftStart], [ShiftEnd], [WorkedDays]) VALUES (1002, N'Elif Polat', N'Temizlik Şefi', CAST(34000.00 AS Decimal(12, 2)), N'5558886666', N'Active', 13, NULL, CAST(N'2023-01-01T00:00:00.000' AS DateTime), N'07:00', N'16:00', 0)
SET IDENTITY_INSERT [dbo].[Employees] OFF
SET IDENTITY_INSERT [dbo].[ExpenseCategories] ON 

INSERT [dbo].[ExpenseCategories] ([ExpenseCategoryId], [CategoryName]) VALUES (1, N'Kira')
INSERT [dbo].[ExpenseCategories] ([ExpenseCategoryId], [CategoryName]) VALUES (2, N'Elektrik')
INSERT [dbo].[ExpenseCategories] ([ExpenseCategoryId], [CategoryName]) VALUES (3, N'Su')
INSERT [dbo].[ExpenseCategories] ([ExpenseCategoryId], [CategoryName]) VALUES (4, N'Isıtma/Soğutma')
INSERT [dbo].[ExpenseCategories] ([ExpenseCategoryId], [CategoryName]) VALUES (5, N'Ortak Alan Temizlik')
INSERT [dbo].[ExpenseCategories] ([ExpenseCategoryId], [CategoryName]) VALUES (6, N'Güvenlik Hizmeti')
INSERT [dbo].[ExpenseCategories] ([ExpenseCategoryId], [CategoryName]) VALUES (7, N'Reklam ve Tanıtım')
INSERT [dbo].[ExpenseCategories] ([ExpenseCategoryId], [CategoryName]) VALUES (1001, N'Bakım ve Onarım')
SET IDENTITY_INSERT [dbo].[ExpenseCategories] OFF
SET IDENTITY_INSERT [dbo].[Expenses] ON 

INSERT [dbo].[Expenses] ([ExpenseId], [ExpenseCategoryId], [Amount], [ExpenseDate], [Description]) VALUES (1, 2, CAST(45000.00 AS Decimal(18, 2)), CAST(N'2025-12-26T01:09:27.660' AS DateTime), N'AVM Genel Elektrik Faturası - Aralık')
INSERT [dbo].[Expenses] ([ExpenseId], [ExpenseCategoryId], [Amount], [ExpenseDate], [Description]) VALUES (2, 3, CAST(12000.00 AS Decimal(18, 2)), CAST(N'2025-12-24T01:09:27.660' AS DateTime), N'AVM Genel Su Faturası - Aralık')
INSERT [dbo].[Expenses] ([ExpenseId], [ExpenseCategoryId], [Amount], [ExpenseDate], [Description]) VALUES (3, 5, CAST(65000.00 AS Decimal(18, 2)), CAST(N'2026-01-03T01:09:27.660' AS DateTime), N'Temizlik Firması Ödemesi (Ocak)')
INSERT [dbo].[Expenses] ([ExpenseId], [ExpenseCategoryId], [Amount], [ExpenseDate], [Description]) VALUES (4, 6, CAST(85000.00 AS Decimal(18, 2)), CAST(N'2026-01-04T01:09:27.660' AS DateTime), N'Güvenlik Firması Hakediş (Ocak)')
INSERT [dbo].[Expenses] ([ExpenseId], [ExpenseCategoryId], [Amount], [ExpenseDate], [Description]) VALUES (5, 4, CAST(180000.00 AS Decimal(18, 2)), CAST(N'2026-01-09T00:27:02.883' AS DateTime), N'test')
INSERT [dbo].[Expenses] ([ExpenseId], [ExpenseCategoryId], [Amount], [ExpenseDate], [Description]) VALUES (1001, 2, CAST(66775.00 AS Decimal(18, 2)), CAST(N'2026-07-05T00:00:00.000' AS DateTime), N'Ortak alan elektrik faturası')
INSERT [dbo].[Expenses] ([ExpenseId], [ExpenseCategoryId], [Amount], [ExpenseDate], [Description]) VALUES (1002, 5, CAST(29782.00 AS Decimal(18, 2)), CAST(N'2026-07-10T00:00:00.000' AS DateTime), N'Temizlik malzemesi ve hizmeti')
INSERT [dbo].[Expenses] ([ExpenseId], [ExpenseCategoryId], [Amount], [ExpenseDate], [Description]) VALUES (1003, 6, CAST(42331.00 AS Decimal(18, 2)), CAST(N'2026-07-15T00:00:00.000' AS DateTime), N'Güvenlik hizmeti')
INSERT [dbo].[Expenses] ([ExpenseId], [ExpenseCategoryId], [Amount], [ExpenseDate], [Description]) VALUES (1004, 1001, CAST(21068.00 AS Decimal(18, 2)), CAST(N'2026-07-20T00:00:00.000' AS DateTime), N'Asansör ve yürüyen merdiven bakımı')
INSERT [dbo].[Expenses] ([ExpenseId], [ExpenseCategoryId], [Amount], [ExpenseDate], [Description]) VALUES (1005, 2, CAST(66868.00 AS Decimal(18, 2)), CAST(N'2026-08-05T00:00:00.000' AS DateTime), N'Ortak alan elektrik faturası')
INSERT [dbo].[Expenses] ([ExpenseId], [ExpenseCategoryId], [Amount], [ExpenseDate], [Description]) VALUES (1006, 5, CAST(29941.00 AS Decimal(18, 2)), CAST(N'2026-08-10T00:00:00.000' AS DateTime), N'Temizlik malzemesi ve hizmeti')
INSERT [dbo].[Expenses] ([ExpenseId], [ExpenseCategoryId], [Amount], [ExpenseDate], [Description]) VALUES (1007, 6, CAST(42488.00 AS Decimal(18, 2)), CAST(N'2026-08-15T00:00:00.000' AS DateTime), N'Güvenlik hizmeti')
INSERT [dbo].[Expenses] ([ExpenseId], [ExpenseCategoryId], [Amount], [ExpenseDate], [Description]) VALUES (1008, 1001, CAST(21289.00 AS Decimal(18, 2)), CAST(N'2026-08-20T00:00:00.000' AS DateTime), N'Asansör ve yürüyen merdiven bakımı')
INSERT [dbo].[Expenses] ([ExpenseId], [ExpenseCategoryId], [Amount], [ExpenseDate], [Description]) VALUES (1009, 2, CAST(66837.00 AS Decimal(18, 2)), CAST(N'2026-09-05T00:00:00.000' AS DateTime), N'Ortak alan elektrik faturası')
INSERT [dbo].[Expenses] ([ExpenseId], [ExpenseCategoryId], [Amount], [ExpenseDate], [Description]) VALUES (1010, 5, CAST(29972.00 AS Decimal(18, 2)), CAST(N'2026-09-10T00:00:00.000' AS DateTime), N'Temizlik malzemesi ve hizmeti')
INSERT [dbo].[Expenses] ([ExpenseId], [ExpenseCategoryId], [Amount], [ExpenseDate], [Description]) VALUES (1011, 6, CAST(42521.00 AS Decimal(18, 2)), CAST(N'2026-09-15T00:00:00.000' AS DateTime), N'Güvenlik hizmeti')
INSERT [dbo].[Expenses] ([ExpenseId], [ExpenseCategoryId], [Amount], [ExpenseDate], [Description]) VALUES (1012, 1001, CAST(21258.00 AS Decimal(18, 2)), CAST(N'2026-09-20T00:00:00.000' AS DateTime), N'Asansör ve yürüyen merdiven bakımı')
INSERT [dbo].[Expenses] ([ExpenseId], [ExpenseCategoryId], [Amount], [ExpenseDate], [Description]) VALUES (1013, 2, CAST(66939.00 AS Decimal(18, 2)), CAST(N'2026-10-05T00:00:00.000' AS DateTime), N'Ortak alan elektrik faturası')
INSERT [dbo].[Expenses] ([ExpenseId], [ExpenseCategoryId], [Amount], [ExpenseDate], [Description]) VALUES (1014, 5, CAST(29882.00 AS Decimal(18, 2)), CAST(N'2026-10-10T00:00:00.000' AS DateTime), N'Temizlik malzemesi ve hizmeti')
INSERT [dbo].[Expenses] ([ExpenseId], [ExpenseCategoryId], [Amount], [ExpenseDate], [Description]) VALUES (1015, 6, CAST(42439.00 AS Decimal(18, 2)), CAST(N'2026-10-15T00:00:00.000' AS DateTime), N'Güvenlik hizmeti')
INSERT [dbo].[Expenses] ([ExpenseId], [ExpenseCategoryId], [Amount], [ExpenseDate], [Description]) VALUES (1016, 1001, CAST(21240.00 AS Decimal(18, 2)), CAST(N'2026-10-20T00:00:00.000' AS DateTime), N'Asansör ve yürüyen merdiven bakımı')
INSERT [dbo].[Expenses] ([ExpenseId], [ExpenseCategoryId], [Amount], [ExpenseDate], [Description]) VALUES (1017, 2, CAST(66904.00 AS Decimal(18, 2)), CAST(N'2026-11-05T00:00:00.000' AS DateTime), N'Ortak alan elektrik faturası')
INSERT [dbo].[Expenses] ([ExpenseId], [ExpenseCategoryId], [Amount], [ExpenseDate], [Description]) VALUES (1018, 5, CAST(29913.00 AS Decimal(18, 2)), CAST(N'2026-11-10T00:00:00.000' AS DateTime), N'Temizlik malzemesi ve hizmeti')
INSERT [dbo].[Expenses] ([ExpenseId], [ExpenseCategoryId], [Amount], [ExpenseDate], [Description]) VALUES (1019, 6, CAST(42468.00 AS Decimal(18, 2)), CAST(N'2026-11-15T00:00:00.000' AS DateTime), N'Güvenlik hizmeti')
INSERT [dbo].[Expenses] ([ExpenseId], [ExpenseCategoryId], [Amount], [ExpenseDate], [Description]) VALUES (1020, 1001, CAST(21205.00 AS Decimal(18, 2)), CAST(N'2026-11-20T00:00:00.000' AS DateTime), N'Asansör ve yürüyen merdiven bakımı')
INSERT [dbo].[Expenses] ([ExpenseId], [ExpenseCategoryId], [Amount], [ExpenseDate], [Description]) VALUES (1021, 2, CAST(67006.00 AS Decimal(18, 2)), CAST(N'2026-12-05T00:00:00.000' AS DateTime), N'Ortak alan elektrik faturası')
INSERT [dbo].[Expenses] ([ExpenseId], [ExpenseCategoryId], [Amount], [ExpenseDate], [Description]) VALUES (1022, 5, CAST(29567.00 AS Decimal(18, 2)), CAST(N'2026-12-10T00:00:00.000' AS DateTime), N'Temizlik malzemesi ve hizmeti')
INSERT [dbo].[Expenses] ([ExpenseId], [ExpenseCategoryId], [Amount], [ExpenseDate], [Description]) VALUES (1023, 6, CAST(42114.00 AS Decimal(18, 2)), CAST(N'2026-12-15T00:00:00.000' AS DateTime), N'Güvenlik hizmeti')
INSERT [dbo].[Expenses] ([ExpenseId], [ExpenseCategoryId], [Amount], [ExpenseDate], [Description]) VALUES (1024, 1001, CAST(20915.00 AS Decimal(18, 2)), CAST(N'2026-12-20T00:00:00.000' AS DateTime), N'Asansör ve yürüyen merdiven bakımı')
SET IDENTITY_INSERT [dbo].[Expenses] OFF
SET IDENTITY_INSERT [dbo].[LeaveRequests] ON 

INSERT [dbo].[LeaveRequests] ([LeaveId], [EmployeeId], [StartDate], [EndDate], [LeaveType], [Reason], [Status], [CreatedAt], [RejectionReason]) VALUES (1, 1, CAST(N'2025-12-30' AS Date), CAST(N'2026-01-04' AS Date), N'Yıllık', N'Tatil', N'Approved', CAST(N'2025-12-20T11:36:53.940' AS DateTime), NULL)
INSERT [dbo].[LeaveRequests] ([LeaveId], [EmployeeId], [StartDate], [EndDate], [LeaveType], [Reason], [Status], [CreatedAt], [RejectionReason]) VALUES (2, 3, CAST(N'2026-01-14' AS Date), CAST(N'2026-01-16' AS Date), N'Hastalık', N'Doktor kontrolü', N'Rejected', CAST(N'2026-01-08T11:36:53.940' AS DateTime), N'Yoğun dönem.')
INSERT [dbo].[LeaveRequests] ([LeaveId], [EmployeeId], [StartDate], [EndDate], [LeaveType], [Reason], [Status], [CreatedAt], [RejectionReason]) VALUES (3, 5, CAST(N'2026-01-19' AS Date), CAST(N'2026-01-21' AS Date), N'Mazeret', N'Şehir dışı', N'Pending', CAST(N'2026-01-09T11:36:53.940' AS DateTime), NULL)
INSERT [dbo].[LeaveRequests] ([LeaveId], [EmployeeId], [StartDate], [EndDate], [LeaveType], [Reason], [Status], [CreatedAt], [RejectionReason]) VALUES (1001, 2, CAST(N'2027-01-06' AS Date), CAST(N'2027-01-08' AS Date), N'Yıllık İzin', N'Şehir dışı seyahat', N'Pending', CAST(N'2026-12-30T18:47:37.267' AS DateTime), NULL)
INSERT [dbo].[LeaveRequests] ([LeaveId], [EmployeeId], [StartDate], [EndDate], [LeaveType], [Reason], [Status], [CreatedAt], [RejectionReason]) VALUES (1002, 23, CAST(N'2027-01-04' AS Date), CAST(N'2027-01-04' AS Date), N'Mazeret', N'Resmi işlem', N'Pending', CAST(N'2026-12-30T18:47:37.267' AS DateTime), NULL)
INSERT [dbo].[LeaveRequests] ([LeaveId], [EmployeeId], [StartDate], [EndDate], [LeaveType], [Reason], [Status], [CreatedAt], [RejectionReason]) VALUES (1003, 1001, CAST(N'2027-01-09' AS Date), CAST(N'2027-01-13' AS Date), N'Yıllık İzin', N'Aile ziyareti', N'Pending', CAST(N'2026-12-30T18:47:37.267' AS DateTime), NULL)
SET IDENTITY_INSERT [dbo].[LeaveRequests] OFF
SET IDENTITY_INSERT [dbo].[Messages] ON 

INSERT [dbo].[Messages] ([MessageId], [SenderId], [ReceiverId], [Content], [SentDate], [IsRead]) VALUES (1, 1, 2, N'Ahmet Bey, aylık raporları ne zaman hazırlarız?', CAST(N'2026-01-04T20:09:27.660' AS DateTime), 0)
INSERT [dbo].[Messages] ([MessageId], [SenderId], [ReceiverId], [Content], [SentDate], [IsRead]) VALUES (2, 2, 1, N'Öğleden sonra sunacağım efendim.', CAST(N'2026-01-04T21:09:27.660' AS DateTime), 1)
INSERT [dbo].[Messages] ([MessageId], [SenderId], [ReceiverId], [Content], [SentDate], [IsRead]) VALUES (3, 5, 2, N'Mavi mağazası olarak klima arızası bildirmek istiyoruz.', CAST(N'2026-01-04T01:09:27.663' AS DateTime), 0)
INSERT [dbo].[Messages] ([MessageId], [SenderId], [ReceiverId], [Content], [SentDate], [IsRead]) VALUES (1001, 1, 12, N'Yılbaşı gecesi için ek güvenlik planını iletir misiniz?', CAST(N'2026-12-30T18:47:37.397' AS DateTime), 0)
INSERT [dbo].[Messages] ([MessageId], [SenderId], [ReceiverId], [Content], [SentDate], [IsRead]) VALUES (1002, 1, 13, N'Yemek katı için ek personel planlandı.', CAST(N'2026-12-30T18:47:37.397' AS DateTime), 0)
SET IDENTITY_INSERT [dbo].[Messages] OFF
SET IDENTITY_INSERT [dbo].[Payments] ON 

INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (11, 53, 1, CAST(50000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'', CAST(N'2026-01-09T13:11:57.470' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1001, 54, 2, CAST(90000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-01-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1002, 55, 3, CAST(75000.00 AS Decimal(12, 2)), N'Kredi Kartı', N'Kira ödemesi', CAST(N'2026-01-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1003, 56, 4, CAST(120000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-01-05T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1004, 57, 5, CAST(40000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-01-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1005, 58, 6, CAST(110000.00 AS Decimal(12, 2)), N'Kredi Kartı', N'Kira ödemesi', CAST(N'2026-01-05T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1006, 59, 10, CAST(10000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-01-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1007, 1001, 1, CAST(50000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-02-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1008, 1002, 1, CAST(50000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-03-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1009, 1003, 1, CAST(50000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-04-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1010, 1004, 1, CAST(50000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-05-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1011, 1005, 1, CAST(50000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-06-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1012, 1006, 1, CAST(50000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-07-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1013, 1007, 1, CAST(50000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-08-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1014, 1008, 1, CAST(50000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-09-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1015, 1009, 1, CAST(50000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-10-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1016, 1010, 1, CAST(50000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-11-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1017, 1011, 1, CAST(50000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-12-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1018, 1012, 2, CAST(90000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-02-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1019, 1013, 2, CAST(90000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-03-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1020, 1014, 2, CAST(90000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-04-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1021, 1015, 2, CAST(90000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-05-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1022, 1016, 2, CAST(90000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-06-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1023, 1017, 2, CAST(90000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-07-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1024, 1018, 2, CAST(90000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-08-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1025, 1019, 2, CAST(90000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-09-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1026, 1020, 2, CAST(90000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-10-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1027, 1021, 2, CAST(90000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-11-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1028, 1022, 2, CAST(90000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-12-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1029, 1023, 3, CAST(75000.00 AS Decimal(12, 2)), N'Kredi Kartı', N'Kira ödemesi', CAST(N'2026-02-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1030, 1024, 3, CAST(75000.00 AS Decimal(12, 2)), N'Kredi Kartı', N'Kira ödemesi', CAST(N'2026-03-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1031, 1025, 3, CAST(75000.00 AS Decimal(12, 2)), N'Kredi Kartı', N'Kira ödemesi', CAST(N'2026-04-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1032, 1026, 3, CAST(75000.00 AS Decimal(12, 2)), N'Kredi Kartı', N'Kira ödemesi', CAST(N'2026-05-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1033, 1027, 3, CAST(75000.00 AS Decimal(12, 2)), N'Kredi Kartı', N'Kira ödemesi', CAST(N'2026-06-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1034, 1028, 3, CAST(75000.00 AS Decimal(12, 2)), N'Kredi Kartı', N'Kira ödemesi', CAST(N'2026-07-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1035, 1029, 3, CAST(75000.00 AS Decimal(12, 2)), N'Kredi Kartı', N'Kira ödemesi', CAST(N'2026-08-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1036, 1030, 3, CAST(75000.00 AS Decimal(12, 2)), N'Kredi Kartı', N'Kira ödemesi', CAST(N'2026-09-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1037, 1031, 3, CAST(75000.00 AS Decimal(12, 2)), N'Kredi Kartı', N'Kira ödemesi', CAST(N'2026-10-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1038, 1032, 3, CAST(75000.00 AS Decimal(12, 2)), N'Kredi Kartı', N'Kira ödemesi', CAST(N'2026-11-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1039, 1033, 3, CAST(75000.00 AS Decimal(12, 2)), N'Kredi Kartı', N'Kira ödemesi', CAST(N'2026-12-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1040, 1034, 4, CAST(120000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-02-05T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1041, 1035, 4, CAST(120000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-03-05T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1042, 1036, 4, CAST(120000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-04-05T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1043, 1037, 4, CAST(120000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-05-05T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1044, 1038, 4, CAST(120000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-06-05T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1045, 1039, 4, CAST(120000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-07-05T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1046, 1040, 4, CAST(120000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-08-05T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1047, 1041, 4, CAST(120000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-09-05T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1048, 1042, 4, CAST(120000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-10-05T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1049, 1043, 4, CAST(120000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-11-05T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1050, 1045, 5, CAST(40000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-02-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1051, 1046, 5, CAST(40000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-03-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1052, 1047, 5, CAST(40000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-04-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1053, 1048, 5, CAST(40000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-05-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1054, 1049, 5, CAST(40000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-06-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1055, 1050, 5, CAST(40000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-07-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1056, 1051, 5, CAST(40000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-08-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1057, 1052, 5, CAST(40000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-09-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1058, 1053, 5, CAST(40000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-10-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1059, 1054, 5, CAST(40000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-11-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1060, 1055, 5, CAST(40000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-12-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1061, 1056, 6, CAST(110000.00 AS Decimal(12, 2)), N'Kredi Kartı', N'Kira ödemesi', CAST(N'2026-02-05T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1062, 1057, 6, CAST(110000.00 AS Decimal(12, 2)), N'Kredi Kartı', N'Kira ödemesi', CAST(N'2026-03-05T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1063, 1058, 6, CAST(110000.00 AS Decimal(12, 2)), N'Kredi Kartı', N'Kira ödemesi', CAST(N'2026-04-05T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1064, 1059, 6, CAST(110000.00 AS Decimal(12, 2)), N'Kredi Kartı', N'Kira ödemesi', CAST(N'2026-05-05T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1065, 1060, 6, CAST(110000.00 AS Decimal(12, 2)), N'Kredi Kartı', N'Kira ödemesi', CAST(N'2026-06-05T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1066, 1061, 6, CAST(110000.00 AS Decimal(12, 2)), N'Kredi Kartı', N'Kira ödemesi', CAST(N'2026-07-05T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1067, 1062, 6, CAST(110000.00 AS Decimal(12, 2)), N'Kredi Kartı', N'Kira ödemesi', CAST(N'2026-08-05T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1068, 1063, 6, CAST(110000.00 AS Decimal(12, 2)), N'Kredi Kartı', N'Kira ödemesi', CAST(N'2026-09-05T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1069, 1064, 6, CAST(110000.00 AS Decimal(12, 2)), N'Kredi Kartı', N'Kira ödemesi', CAST(N'2026-10-05T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1070, 1065, 6, CAST(110000.00 AS Decimal(12, 2)), N'Kredi Kartı', N'Kira ödemesi', CAST(N'2026-11-05T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1071, 1066, 6, CAST(110000.00 AS Decimal(12, 2)), N'Kredi Kartı', N'Kira ödemesi', CAST(N'2026-12-05T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1072, 1067, 7, CAST(37500.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-02-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1073, 1068, 7, CAST(37500.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-03-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1074, 1069, 7, CAST(37500.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-04-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1075, 1070, 7, CAST(37500.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-05-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1076, 1071, 7, CAST(37500.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-06-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1077, 1072, 7, CAST(37500.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-07-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1078, 1073, 7, CAST(37500.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-08-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1079, 1074, 7, CAST(37500.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-09-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1080, 1075, 7, CAST(37500.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-10-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1081, 1076, 7, CAST(37500.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-11-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1082, 1077, 7, CAST(18750.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-12-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1083, 1078, 8, CAST(31250.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-02-05T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1084, 1079, 8, CAST(31250.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-03-05T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1085, 1080, 8, CAST(31250.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-04-05T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1086, 1081, 8, CAST(31250.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-05-05T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1087, 1082, 8, CAST(31250.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-06-05T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1088, 1083, 8, CAST(31250.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-07-05T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1089, 1084, 8, CAST(31250.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-08-05T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1090, 1085, 8, CAST(31250.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-09-05T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1091, 1086, 8, CAST(31250.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-10-05T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1092, 1087, 8, CAST(31250.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-11-05T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1093, 1088, 9, CAST(25000.00 AS Decimal(12, 2)), N'Kredi Kartı', N'Kira ödemesi', CAST(N'2026-02-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1094, 1089, 9, CAST(25000.00 AS Decimal(12, 2)), N'Kredi Kartı', N'Kira ödemesi', CAST(N'2026-03-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1095, 1090, 9, CAST(25000.00 AS Decimal(12, 2)), N'Kredi Kartı', N'Kira ödemesi', CAST(N'2026-04-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1096, 1091, 9, CAST(25000.00 AS Decimal(12, 2)), N'Kredi Kartı', N'Kira ödemesi', CAST(N'2026-05-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1097, 1092, 9, CAST(25000.00 AS Decimal(12, 2)), N'Kredi Kartı', N'Kira ödemesi', CAST(N'2026-06-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1098, 1093, 9, CAST(25000.00 AS Decimal(12, 2)), N'Kredi Kartı', N'Kira ödemesi', CAST(N'2026-07-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1099, 1094, 9, CAST(25000.00 AS Decimal(12, 2)), N'Kredi Kartı', N'Kira ödemesi', CAST(N'2026-08-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1100, 1095, 9, CAST(25000.00 AS Decimal(12, 2)), N'Kredi Kartı', N'Kira ödemesi', CAST(N'2026-09-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1101, 1096, 9, CAST(25000.00 AS Decimal(12, 2)), N'Kredi Kartı', N'Kira ödemesi', CAST(N'2026-10-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1102, 1099, 10, CAST(10000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-02-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1103, 1100, 10, CAST(10000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-03-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1104, 1101, 10, CAST(10000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-04-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1105, 1102, 10, CAST(10000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-05-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1106, 1103, 10, CAST(10000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-06-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1107, 1104, 10, CAST(10000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-07-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1108, 1105, 10, CAST(10000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-08-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1109, 1106, 10, CAST(10000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-09-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1110, 1107, 10, CAST(10000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-10-01T10:00:00.000' AS DateTime))
INSERT [dbo].[Payments] ([PaymentId], [RentId], [TenantId], [Amount], [PaymentType], [Description], [PaidAt]) VALUES (1111, 1108, 10, CAST(10000.00 AS Decimal(12, 2)), N'Banka Havalesi', N'Kira ödemesi', CAST(N'2026-11-01T10:00:00.000' AS DateTime))
SET IDENTITY_INSERT [dbo].[Payments] OFF
SET IDENTITY_INSERT [dbo].[Rents] ON 

INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (53, 1, CAST(N'2026-01-01' AS Date), CAST(50000.00 AS Decimal(12, 2)), 1, CAST(N'2026-01-09T13:11:57.627' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (54, 2, CAST(N'2026-01-01' AS Date), CAST(90000.00 AS Decimal(12, 2)), 1, CAST(N'2026-01-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (55, 3, CAST(N'2026-01-01' AS Date), CAST(75000.00 AS Decimal(12, 2)), 1, CAST(N'2026-01-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (56, 4, CAST(N'2026-01-01' AS Date), CAST(120000.00 AS Decimal(12, 2)), 1, CAST(N'2026-01-05T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (57, 5, CAST(N'2026-01-01' AS Date), CAST(40000.00 AS Decimal(12, 2)), 1, CAST(N'2026-01-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (58, 6, CAST(N'2026-01-01' AS Date), CAST(110000.00 AS Decimal(12, 2)), 1, CAST(N'2026-01-05T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (59, 10, CAST(N'2026-01-01' AS Date), CAST(10000.00 AS Decimal(12, 2)), 1, CAST(N'2026-01-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1001, 1, CAST(N'2026-02-01' AS Date), CAST(50000.00 AS Decimal(12, 2)), 1, CAST(N'2026-02-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1002, 1, CAST(N'2026-03-01' AS Date), CAST(50000.00 AS Decimal(12, 2)), 1, CAST(N'2026-03-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1003, 1, CAST(N'2026-04-01' AS Date), CAST(50000.00 AS Decimal(12, 2)), 1, CAST(N'2026-04-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1004, 1, CAST(N'2026-05-01' AS Date), CAST(50000.00 AS Decimal(12, 2)), 1, CAST(N'2026-05-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1005, 1, CAST(N'2026-06-01' AS Date), CAST(50000.00 AS Decimal(12, 2)), 1, CAST(N'2026-06-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1006, 1, CAST(N'2026-07-01' AS Date), CAST(50000.00 AS Decimal(12, 2)), 1, CAST(N'2026-07-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1007, 1, CAST(N'2026-08-01' AS Date), CAST(50000.00 AS Decimal(12, 2)), 1, CAST(N'2026-08-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1008, 1, CAST(N'2026-09-01' AS Date), CAST(50000.00 AS Decimal(12, 2)), 1, CAST(N'2026-09-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1009, 1, CAST(N'2026-10-01' AS Date), CAST(50000.00 AS Decimal(12, 2)), 1, CAST(N'2026-10-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1010, 1, CAST(N'2026-11-01' AS Date), CAST(50000.00 AS Decimal(12, 2)), 1, CAST(N'2026-11-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1011, 1, CAST(N'2026-12-01' AS Date), CAST(50000.00 AS Decimal(12, 2)), 1, CAST(N'2026-12-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1012, 2, CAST(N'2026-02-01' AS Date), CAST(90000.00 AS Decimal(12, 2)), 1, CAST(N'2026-02-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1013, 2, CAST(N'2026-03-01' AS Date), CAST(90000.00 AS Decimal(12, 2)), 1, CAST(N'2026-03-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1014, 2, CAST(N'2026-04-01' AS Date), CAST(90000.00 AS Decimal(12, 2)), 1, CAST(N'2026-04-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1015, 2, CAST(N'2026-05-01' AS Date), CAST(90000.00 AS Decimal(12, 2)), 1, CAST(N'2026-05-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1016, 2, CAST(N'2026-06-01' AS Date), CAST(90000.00 AS Decimal(12, 2)), 1, CAST(N'2026-06-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1017, 2, CAST(N'2026-07-01' AS Date), CAST(90000.00 AS Decimal(12, 2)), 1, CAST(N'2026-07-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1018, 2, CAST(N'2026-08-01' AS Date), CAST(90000.00 AS Decimal(12, 2)), 1, CAST(N'2026-08-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1019, 2, CAST(N'2026-09-01' AS Date), CAST(90000.00 AS Decimal(12, 2)), 1, CAST(N'2026-09-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1020, 2, CAST(N'2026-10-01' AS Date), CAST(90000.00 AS Decimal(12, 2)), 1, CAST(N'2026-10-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1021, 2, CAST(N'2026-11-01' AS Date), CAST(90000.00 AS Decimal(12, 2)), 1, CAST(N'2026-11-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1022, 2, CAST(N'2026-12-01' AS Date), CAST(90000.00 AS Decimal(12, 2)), 1, CAST(N'2026-12-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1023, 3, CAST(N'2026-02-01' AS Date), CAST(75000.00 AS Decimal(12, 2)), 1, CAST(N'2026-02-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1024, 3, CAST(N'2026-03-01' AS Date), CAST(75000.00 AS Decimal(12, 2)), 1, CAST(N'2026-03-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1025, 3, CAST(N'2026-04-01' AS Date), CAST(75000.00 AS Decimal(12, 2)), 1, CAST(N'2026-04-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1026, 3, CAST(N'2026-05-01' AS Date), CAST(75000.00 AS Decimal(12, 2)), 1, CAST(N'2026-05-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1027, 3, CAST(N'2026-06-01' AS Date), CAST(75000.00 AS Decimal(12, 2)), 1, CAST(N'2026-06-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1028, 3, CAST(N'2026-07-01' AS Date), CAST(75000.00 AS Decimal(12, 2)), 1, CAST(N'2026-07-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1029, 3, CAST(N'2026-08-01' AS Date), CAST(75000.00 AS Decimal(12, 2)), 1, CAST(N'2026-08-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1030, 3, CAST(N'2026-09-01' AS Date), CAST(75000.00 AS Decimal(12, 2)), 1, CAST(N'2026-09-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1031, 3, CAST(N'2026-10-01' AS Date), CAST(75000.00 AS Decimal(12, 2)), 1, CAST(N'2026-10-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1032, 3, CAST(N'2026-11-01' AS Date), CAST(75000.00 AS Decimal(12, 2)), 1, CAST(N'2026-11-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1033, 3, CAST(N'2026-12-01' AS Date), CAST(75000.00 AS Decimal(12, 2)), 1, CAST(N'2026-12-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1034, 4, CAST(N'2026-02-01' AS Date), CAST(120000.00 AS Decimal(12, 2)), 1, CAST(N'2026-02-05T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1035, 4, CAST(N'2026-03-01' AS Date), CAST(120000.00 AS Decimal(12, 2)), 1, CAST(N'2026-03-05T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1036, 4, CAST(N'2026-04-01' AS Date), CAST(120000.00 AS Decimal(12, 2)), 1, CAST(N'2026-04-05T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1037, 4, CAST(N'2026-05-01' AS Date), CAST(120000.00 AS Decimal(12, 2)), 1, CAST(N'2026-05-05T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1038, 4, CAST(N'2026-06-01' AS Date), CAST(120000.00 AS Decimal(12, 2)), 1, CAST(N'2026-06-05T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1039, 4, CAST(N'2026-07-01' AS Date), CAST(120000.00 AS Decimal(12, 2)), 1, CAST(N'2026-07-05T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1040, 4, CAST(N'2026-08-01' AS Date), CAST(120000.00 AS Decimal(12, 2)), 1, CAST(N'2026-08-05T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1041, 4, CAST(N'2026-09-01' AS Date), CAST(120000.00 AS Decimal(12, 2)), 1, CAST(N'2026-09-05T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1042, 4, CAST(N'2026-10-01' AS Date), CAST(120000.00 AS Decimal(12, 2)), 1, CAST(N'2026-10-05T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1043, 4, CAST(N'2026-11-01' AS Date), CAST(120000.00 AS Decimal(12, 2)), 1, CAST(N'2026-11-05T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1044, 4, CAST(N'2026-12-01' AS Date), CAST(120000.00 AS Decimal(12, 2)), 0, NULL, CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1045, 5, CAST(N'2026-02-01' AS Date), CAST(40000.00 AS Decimal(12, 2)), 1, CAST(N'2026-02-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1046, 5, CAST(N'2026-03-01' AS Date), CAST(40000.00 AS Decimal(12, 2)), 1, CAST(N'2026-03-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1047, 5, CAST(N'2026-04-01' AS Date), CAST(40000.00 AS Decimal(12, 2)), 1, CAST(N'2026-04-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1048, 5, CAST(N'2026-05-01' AS Date), CAST(40000.00 AS Decimal(12, 2)), 1, CAST(N'2026-05-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1049, 5, CAST(N'2026-06-01' AS Date), CAST(40000.00 AS Decimal(12, 2)), 1, CAST(N'2026-06-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1050, 5, CAST(N'2026-07-01' AS Date), CAST(40000.00 AS Decimal(12, 2)), 1, CAST(N'2026-07-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1051, 5, CAST(N'2026-08-01' AS Date), CAST(40000.00 AS Decimal(12, 2)), 1, CAST(N'2026-08-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1052, 5, CAST(N'2026-09-01' AS Date), CAST(40000.00 AS Decimal(12, 2)), 1, CAST(N'2026-09-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1053, 5, CAST(N'2026-10-01' AS Date), CAST(40000.00 AS Decimal(12, 2)), 1, CAST(N'2026-10-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1054, 5, CAST(N'2026-11-01' AS Date), CAST(40000.00 AS Decimal(12, 2)), 1, CAST(N'2026-11-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1055, 5, CAST(N'2026-12-01' AS Date), CAST(40000.00 AS Decimal(12, 2)), 1, CAST(N'2026-12-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1056, 6, CAST(N'2026-02-01' AS Date), CAST(110000.00 AS Decimal(12, 2)), 1, CAST(N'2026-02-05T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1057, 6, CAST(N'2026-03-01' AS Date), CAST(110000.00 AS Decimal(12, 2)), 1, CAST(N'2026-03-05T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1058, 6, CAST(N'2026-04-01' AS Date), CAST(110000.00 AS Decimal(12, 2)), 1, CAST(N'2026-04-05T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1059, 6, CAST(N'2026-05-01' AS Date), CAST(110000.00 AS Decimal(12, 2)), 1, CAST(N'2026-05-05T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1060, 6, CAST(N'2026-06-01' AS Date), CAST(110000.00 AS Decimal(12, 2)), 1, CAST(N'2026-06-05T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1061, 6, CAST(N'2026-07-01' AS Date), CAST(110000.00 AS Decimal(12, 2)), 1, CAST(N'2026-07-05T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1062, 6, CAST(N'2026-08-01' AS Date), CAST(110000.00 AS Decimal(12, 2)), 1, CAST(N'2026-08-05T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1063, 6, CAST(N'2026-09-01' AS Date), CAST(110000.00 AS Decimal(12, 2)), 1, CAST(N'2026-09-05T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1064, 6, CAST(N'2026-10-01' AS Date), CAST(110000.00 AS Decimal(12, 2)), 1, CAST(N'2026-10-05T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1065, 6, CAST(N'2026-11-01' AS Date), CAST(110000.00 AS Decimal(12, 2)), 1, CAST(N'2026-11-05T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1066, 6, CAST(N'2026-12-01' AS Date), CAST(110000.00 AS Decimal(12, 2)), 1, CAST(N'2026-12-05T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1067, 1001, CAST(N'2026-02-01' AS Date), CAST(37500.00 AS Decimal(12, 2)), 1, CAST(N'2026-02-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1068, 1001, CAST(N'2026-03-01' AS Date), CAST(37500.00 AS Decimal(12, 2)), 1, CAST(N'2026-03-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1069, 1001, CAST(N'2026-04-01' AS Date), CAST(37500.00 AS Decimal(12, 2)), 1, CAST(N'2026-04-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1070, 1001, CAST(N'2026-05-01' AS Date), CAST(37500.00 AS Decimal(12, 2)), 1, CAST(N'2026-05-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1071, 1001, CAST(N'2026-06-01' AS Date), CAST(37500.00 AS Decimal(12, 2)), 1, CAST(N'2026-06-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1072, 1001, CAST(N'2026-07-01' AS Date), CAST(37500.00 AS Decimal(12, 2)), 1, CAST(N'2026-07-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1073, 1001, CAST(N'2026-08-01' AS Date), CAST(37500.00 AS Decimal(12, 2)), 1, CAST(N'2026-08-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1074, 1001, CAST(N'2026-09-01' AS Date), CAST(37500.00 AS Decimal(12, 2)), 1, CAST(N'2026-09-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1075, 1001, CAST(N'2026-10-01' AS Date), CAST(37500.00 AS Decimal(12, 2)), 1, CAST(N'2026-10-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1076, 1001, CAST(N'2026-11-01' AS Date), CAST(37500.00 AS Decimal(12, 2)), 1, CAST(N'2026-11-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1077, 1001, CAST(N'2026-12-01' AS Date), CAST(37500.00 AS Decimal(12, 2)), 0, NULL, CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1078, 1002, CAST(N'2026-02-01' AS Date), CAST(31250.00 AS Decimal(12, 2)), 1, CAST(N'2026-02-05T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1079, 1002, CAST(N'2026-03-01' AS Date), CAST(31250.00 AS Decimal(12, 2)), 1, CAST(N'2026-03-05T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1080, 1002, CAST(N'2026-04-01' AS Date), CAST(31250.00 AS Decimal(12, 2)), 1, CAST(N'2026-04-05T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1081, 1002, CAST(N'2026-05-01' AS Date), CAST(31250.00 AS Decimal(12, 2)), 1, CAST(N'2026-05-05T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1082, 1002, CAST(N'2026-06-01' AS Date), CAST(31250.00 AS Decimal(12, 2)), 1, CAST(N'2026-06-05T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1083, 1002, CAST(N'2026-07-01' AS Date), CAST(31250.00 AS Decimal(12, 2)), 1, CAST(N'2026-07-05T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1084, 1002, CAST(N'2026-08-01' AS Date), CAST(31250.00 AS Decimal(12, 2)), 1, CAST(N'2026-08-05T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1085, 1002, CAST(N'2026-09-01' AS Date), CAST(31250.00 AS Decimal(12, 2)), 1, CAST(N'2026-09-05T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1086, 1002, CAST(N'2026-10-01' AS Date), CAST(31250.00 AS Decimal(12, 2)), 1, CAST(N'2026-10-05T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1087, 1002, CAST(N'2026-11-01' AS Date), CAST(31250.00 AS Decimal(12, 2)), 1, CAST(N'2026-11-05T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1088, 1003, CAST(N'2026-02-01' AS Date), CAST(25000.00 AS Decimal(12, 2)), 1, CAST(N'2026-02-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1089, 1003, CAST(N'2026-03-01' AS Date), CAST(25000.00 AS Decimal(12, 2)), 1, CAST(N'2026-03-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1090, 1003, CAST(N'2026-04-01' AS Date), CAST(25000.00 AS Decimal(12, 2)), 1, CAST(N'2026-04-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1091, 1003, CAST(N'2026-05-01' AS Date), CAST(25000.00 AS Decimal(12, 2)), 1, CAST(N'2026-05-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1092, 1003, CAST(N'2026-06-01' AS Date), CAST(25000.00 AS Decimal(12, 2)), 1, CAST(N'2026-06-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1093, 1003, CAST(N'2026-07-01' AS Date), CAST(25000.00 AS Decimal(12, 2)), 1, CAST(N'2026-07-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1094, 1003, CAST(N'2026-08-01' AS Date), CAST(25000.00 AS Decimal(12, 2)), 1, CAST(N'2026-08-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1095, 1003, CAST(N'2026-09-01' AS Date), CAST(25000.00 AS Decimal(12, 2)), 1, CAST(N'2026-09-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1096, 1003, CAST(N'2026-10-01' AS Date), CAST(25000.00 AS Decimal(12, 2)), 1, CAST(N'2026-10-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1097, 1003, CAST(N'2026-11-01' AS Date), CAST(25000.00 AS Decimal(12, 2)), 0, NULL, CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1098, 1003, CAST(N'2026-12-01' AS Date), CAST(25000.00 AS Decimal(12, 2)), 0, NULL, CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1099, 10, CAST(N'2026-02-01' AS Date), CAST(10000.00 AS Decimal(12, 2)), 1, CAST(N'2026-02-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1100, 10, CAST(N'2026-03-01' AS Date), CAST(10000.00 AS Decimal(12, 2)), 1, CAST(N'2026-03-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1101, 10, CAST(N'2026-04-01' AS Date), CAST(10000.00 AS Decimal(12, 2)), 1, CAST(N'2026-04-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1102, 10, CAST(N'2026-05-01' AS Date), CAST(10000.00 AS Decimal(12, 2)), 1, CAST(N'2026-05-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1103, 10, CAST(N'2026-06-01' AS Date), CAST(10000.00 AS Decimal(12, 2)), 1, CAST(N'2026-06-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1104, 10, CAST(N'2026-07-01' AS Date), CAST(10000.00 AS Decimal(12, 2)), 1, CAST(N'2026-07-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1105, 10, CAST(N'2026-08-01' AS Date), CAST(10000.00 AS Decimal(12, 2)), 1, CAST(N'2026-08-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1106, 10, CAST(N'2026-09-01' AS Date), CAST(10000.00 AS Decimal(12, 2)), 1, CAST(N'2026-09-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1107, 10, CAST(N'2026-10-01' AS Date), CAST(10000.00 AS Decimal(12, 2)), 1, CAST(N'2026-10-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
INSERT [dbo].[Rents] ([RentId], [ContractId], [RentMonth], [Amount], [IsPaid], [PaidAt], [LateFee]) VALUES (1108, 10, CAST(N'2026-11-01' AS Date), CAST(10000.00 AS Decimal(12, 2)), 1, CAST(N'2026-11-01T10:00:00.000' AS DateTime), CAST(0.00 AS Decimal(12, 2)))
SET IDENTITY_INSERT [dbo].[Rents] OFF
SET IDENTITY_INSERT [dbo].[Roles] ON 

INSERT [dbo].[Roles] ([RoleId], [RoleName]) VALUES (1, N'Yonetici')
INSERT [dbo].[Roles] ([RoleId], [RoleName]) VALUES (2, N'Personel')
INSERT [dbo].[Roles] ([RoleId], [RoleName]) VALUES (3, N'Kiraci')
SET IDENTITY_INSERT [dbo].[Roles] OFF
SET IDENTITY_INSERT [dbo].[ServiceRequests] ON 

INSERT [dbo].[ServiceRequests] ([RequestId], [StoreId], [RequestType], [Description], [Status], [CreatedAt], [ResolvedAt]) VALUES (1, 1, N'Elektrik', N'Vitrin spot ışıkları yanmıyor', N'Pending', CAST(N'2026-01-09T11:36:53.940' AS DateTime), NULL)
INSERT [dbo].[ServiceRequests] ([RequestId], [StoreId], [RequestType], [Description], [Status], [CreatedAt], [ResolvedAt]) VALUES (2, 7, N'Mekanik', N'Klimadan su damlıyor', N'Resolved', CAST(N'2026-01-04T11:36:53.940' AS DateTime), NULL)
INSERT [dbo].[ServiceRequests] ([RequestId], [StoreId], [RequestType], [Description], [Status], [CreatedAt], [ResolvedAt]) VALUES (3, 9, N'Temizlik', N'Food court masaları kirli', N'Pending', CAST(N'2026-01-09T09:36:53.940' AS DateTime), NULL)
INSERT [dbo].[ServiceRequests] ([RequestId], [StoreId], [RequestType], [Description], [Status], [CreatedAt], [ResolvedAt]) VALUES (1001, 3, N'Elektrik', N'Deneme kabini aydınlatması arızalı', N'Pending', CAST(N'2026-12-29T18:47:37.313' AS DateTime), NULL)
INSERT [dbo].[ServiceRequests] ([RequestId], [StoreId], [RequestType], [Description], [Status], [CreatedAt], [ResolvedAt]) VALUES (1002, 4, N'Mekanik', N'Yürüyen merdiven sesli çalışıyor', N'Resolved', CAST(N'2026-12-24T18:47:37.313' AS DateTime), CAST(N'2026-12-25T18:47:37.313' AS DateTime))
INSERT [dbo].[ServiceRequests] ([RequestId], [StoreId], [RequestType], [Description], [Status], [CreatedAt], [ResolvedAt]) VALUES (1003, 5, N'Güvenlik', N'Giriş alarm sensörü ötmüyor', N'Pending', CAST(N'2026-12-30T18:47:37.313' AS DateTime), NULL)
SET IDENTITY_INSERT [dbo].[ServiceRequests] OFF
SET IDENTITY_INSERT [dbo].[Shifts] ON 

INSERT [dbo].[Shifts] ([ShiftId], [EmployeeId], [StartTime], [EndTime], [Location], [Note]) VALUES (1, 22, CAST(N'2026-12-30T08:00:00.000' AS DateTime), CAST(N'2026-12-30T17:00:00.000' AS DateTime), N'Ana Giriş', NULL)
INSERT [dbo].[Shifts] ([ShiftId], [EmployeeId], [StartTime], [EndTime], [Location], [Note]) VALUES (2, 22, CAST(N'2026-12-31T08:00:00.000' AS DateTime), CAST(N'2026-12-31T17:00:00.000' AS DateTime), N'Ana Giriş', NULL)
INSERT [dbo].[Shifts] ([ShiftId], [EmployeeId], [StartTime], [EndTime], [Location], [Note]) VALUES (3, 22, CAST(N'2027-01-01T08:00:00.000' AS DateTime), CAST(N'2027-01-01T17:00:00.000' AS DateTime), N'Ana Giriş', NULL)
INSERT [dbo].[Shifts] ([ShiftId], [EmployeeId], [StartTime], [EndTime], [Location], [Note]) VALUES (4, 22, CAST(N'2027-01-02T08:00:00.000' AS DateTime), CAST(N'2027-01-02T17:00:00.000' AS DateTime), N'Ana Giriş', NULL)
INSERT [dbo].[Shifts] ([ShiftId], [EmployeeId], [StartTime], [EndTime], [Location], [Note]) VALUES (5, 22, CAST(N'2027-01-03T08:00:00.000' AS DateTime), CAST(N'2027-01-03T17:00:00.000' AS DateTime), N'Ana Giriş', NULL)
INSERT [dbo].[Shifts] ([ShiftId], [EmployeeId], [StartTime], [EndTime], [Location], [Note]) VALUES (6, 22, CAST(N'2027-01-04T08:00:00.000' AS DateTime), CAST(N'2027-01-04T17:00:00.000' AS DateTime), N'Ana Giriş', NULL)
INSERT [dbo].[Shifts] ([ShiftId], [EmployeeId], [StartTime], [EndTime], [Location], [Note]) VALUES (7, 23, CAST(N'2026-12-30T07:00:00.000' AS DateTime), CAST(N'2026-12-30T16:00:00.000' AS DateTime), N'Yemek Katı', NULL)
INSERT [dbo].[Shifts] ([ShiftId], [EmployeeId], [StartTime], [EndTime], [Location], [Note]) VALUES (8, 23, CAST(N'2026-12-31T07:00:00.000' AS DateTime), CAST(N'2026-12-31T16:00:00.000' AS DateTime), N'Yemek Katı', NULL)
INSERT [dbo].[Shifts] ([ShiftId], [EmployeeId], [StartTime], [EndTime], [Location], [Note]) VALUES (9, 23, CAST(N'2027-01-01T07:00:00.000' AS DateTime), CAST(N'2027-01-01T16:00:00.000' AS DateTime), N'Yemek Katı', NULL)
INSERT [dbo].[Shifts] ([ShiftId], [EmployeeId], [StartTime], [EndTime], [Location], [Note]) VALUES (10, 23, CAST(N'2027-01-02T07:00:00.000' AS DateTime), CAST(N'2027-01-02T16:00:00.000' AS DateTime), N'Yemek Katı', NULL)
INSERT [dbo].[Shifts] ([ShiftId], [EmployeeId], [StartTime], [EndTime], [Location], [Note]) VALUES (11, 23, CAST(N'2027-01-03T07:00:00.000' AS DateTime), CAST(N'2027-01-03T16:00:00.000' AS DateTime), N'Yemek Katı', NULL)
INSERT [dbo].[Shifts] ([ShiftId], [EmployeeId], [StartTime], [EndTime], [Location], [Note]) VALUES (12, 23, CAST(N'2027-01-05T07:00:00.000' AS DateTime), CAST(N'2027-01-05T16:00:00.000' AS DateTime), N'Yemek Katı', NULL)
INSERT [dbo].[Shifts] ([ShiftId], [EmployeeId], [StartTime], [EndTime], [Location], [Note]) VALUES (13, 24, CAST(N'2026-12-30T08:00:00.000' AS DateTime), CAST(N'2026-12-30T17:00:00.000' AS DateTime), N'Teknik Oda', NULL)
INSERT [dbo].[Shifts] ([ShiftId], [EmployeeId], [StartTime], [EndTime], [Location], [Note]) VALUES (14, 24, CAST(N'2026-12-31T08:00:00.000' AS DateTime), CAST(N'2026-12-31T17:00:00.000' AS DateTime), N'Teknik Oda', NULL)
INSERT [dbo].[Shifts] ([ShiftId], [EmployeeId], [StartTime], [EndTime], [Location], [Note]) VALUES (15, 24, CAST(N'2027-01-01T08:00:00.000' AS DateTime), CAST(N'2027-01-01T17:00:00.000' AS DateTime), N'Teknik Oda', NULL)
INSERT [dbo].[Shifts] ([ShiftId], [EmployeeId], [StartTime], [EndTime], [Location], [Note]) VALUES (16, 24, CAST(N'2027-01-02T08:00:00.000' AS DateTime), CAST(N'2027-01-02T17:00:00.000' AS DateTime), N'Teknik Oda', NULL)
INSERT [dbo].[Shifts] ([ShiftId], [EmployeeId], [StartTime], [EndTime], [Location], [Note]) VALUES (17, 24, CAST(N'2027-01-04T08:00:00.000' AS DateTime), CAST(N'2027-01-04T17:00:00.000' AS DateTime), N'Teknik Oda', NULL)
INSERT [dbo].[Shifts] ([ShiftId], [EmployeeId], [StartTime], [EndTime], [Location], [Note]) VALUES (18, 24, CAST(N'2027-01-05T08:00:00.000' AS DateTime), CAST(N'2027-01-05T17:00:00.000' AS DateTime), N'Teknik Oda', NULL)
INSERT [dbo].[Shifts] ([ShiftId], [EmployeeId], [StartTime], [EndTime], [Location], [Note]) VALUES (19, 25, CAST(N'2026-12-30T10:00:00.000' AS DateTime), CAST(N'2026-12-30T19:00:00.000' AS DateTime), N'Danışma Bankosu', NULL)
INSERT [dbo].[Shifts] ([ShiftId], [EmployeeId], [StartTime], [EndTime], [Location], [Note]) VALUES (20, 25, CAST(N'2026-12-31T10:00:00.000' AS DateTime), CAST(N'2026-12-31T19:00:00.000' AS DateTime), N'Danışma Bankosu', NULL)
INSERT [dbo].[Shifts] ([ShiftId], [EmployeeId], [StartTime], [EndTime], [Location], [Note]) VALUES (21, 25, CAST(N'2027-01-01T10:00:00.000' AS DateTime), CAST(N'2027-01-01T19:00:00.000' AS DateTime), N'Danışma Bankosu', NULL)
INSERT [dbo].[Shifts] ([ShiftId], [EmployeeId], [StartTime], [EndTime], [Location], [Note]) VALUES (22, 25, CAST(N'2027-01-03T10:00:00.000' AS DateTime), CAST(N'2027-01-03T19:00:00.000' AS DateTime), N'Danışma Bankosu', NULL)
INSERT [dbo].[Shifts] ([ShiftId], [EmployeeId], [StartTime], [EndTime], [Location], [Note]) VALUES (23, 25, CAST(N'2027-01-04T10:00:00.000' AS DateTime), CAST(N'2027-01-04T19:00:00.000' AS DateTime), N'Danışma Bankosu', NULL)
INSERT [dbo].[Shifts] ([ShiftId], [EmployeeId], [StartTime], [EndTime], [Location], [Note]) VALUES (24, 25, CAST(N'2027-01-05T10:00:00.000' AS DateTime), CAST(N'2027-01-05T19:00:00.000' AS DateTime), N'Danışma Bankosu', NULL)
INSERT [dbo].[Shifts] ([ShiftId], [EmployeeId], [StartTime], [EndTime], [Location], [Note]) VALUES (25, 1001, CAST(N'2026-12-31T08:00:00.000' AS DateTime), CAST(N'2026-12-31T17:00:00.000' AS DateTime), N'Ana Giriş', NULL)
INSERT [dbo].[Shifts] ([ShiftId], [EmployeeId], [StartTime], [EndTime], [Location], [Note]) VALUES (26, 1001, CAST(N'2027-01-01T08:00:00.000' AS DateTime), CAST(N'2027-01-01T17:00:00.000' AS DateTime), N'Ana Giriş', NULL)
INSERT [dbo].[Shifts] ([ShiftId], [EmployeeId], [StartTime], [EndTime], [Location], [Note]) VALUES (27, 1001, CAST(N'2027-01-02T08:00:00.000' AS DateTime), CAST(N'2027-01-02T17:00:00.000' AS DateTime), N'Ana Giriş', NULL)
INSERT [dbo].[Shifts] ([ShiftId], [EmployeeId], [StartTime], [EndTime], [Location], [Note]) VALUES (28, 1001, CAST(N'2027-01-03T08:00:00.000' AS DateTime), CAST(N'2027-01-03T17:00:00.000' AS DateTime), N'Ana Giriş', NULL)
INSERT [dbo].[Shifts] ([ShiftId], [EmployeeId], [StartTime], [EndTime], [Location], [Note]) VALUES (29, 1001, CAST(N'2027-01-04T08:00:00.000' AS DateTime), CAST(N'2027-01-04T17:00:00.000' AS DateTime), N'Ana Giriş', NULL)
INSERT [dbo].[Shifts] ([ShiftId], [EmployeeId], [StartTime], [EndTime], [Location], [Note]) VALUES (30, 1001, CAST(N'2027-01-05T08:00:00.000' AS DateTime), CAST(N'2027-01-05T17:00:00.000' AS DateTime), N'Ana Giriş', NULL)
INSERT [dbo].[Shifts] ([ShiftId], [EmployeeId], [StartTime], [EndTime], [Location], [Note]) VALUES (31, 1002, CAST(N'2026-12-30T07:00:00.000' AS DateTime), CAST(N'2026-12-30T16:00:00.000' AS DateTime), N'Yemek Katı', NULL)
INSERT [dbo].[Shifts] ([ShiftId], [EmployeeId], [StartTime], [EndTime], [Location], [Note]) VALUES (32, 1002, CAST(N'2026-12-31T07:00:00.000' AS DateTime), CAST(N'2026-12-31T16:00:00.000' AS DateTime), N'Yemek Katı', NULL)
INSERT [dbo].[Shifts] ([ShiftId], [EmployeeId], [StartTime], [EndTime], [Location], [Note]) VALUES (33, 1002, CAST(N'2027-01-01T07:00:00.000' AS DateTime), CAST(N'2027-01-01T16:00:00.000' AS DateTime), N'Yemek Katı', NULL)
INSERT [dbo].[Shifts] ([ShiftId], [EmployeeId], [StartTime], [EndTime], [Location], [Note]) VALUES (34, 1002, CAST(N'2027-01-02T07:00:00.000' AS DateTime), CAST(N'2027-01-02T16:00:00.000' AS DateTime), N'Yemek Katı', NULL)
INSERT [dbo].[Shifts] ([ShiftId], [EmployeeId], [StartTime], [EndTime], [Location], [Note]) VALUES (35, 1002, CAST(N'2027-01-03T07:00:00.000' AS DateTime), CAST(N'2027-01-03T16:00:00.000' AS DateTime), N'Yemek Katı', NULL)
INSERT [dbo].[Shifts] ([ShiftId], [EmployeeId], [StartTime], [EndTime], [Location], [Note]) VALUES (36, 1002, CAST(N'2027-01-04T07:00:00.000' AS DateTime), CAST(N'2027-01-04T16:00:00.000' AS DateTime), N'Yemek Katı', NULL)
SET IDENTITY_INSERT [dbo].[Shifts] OFF
SET IDENTITY_INSERT [dbo].[Stores] ON 

INSERT [dbo].[Stores] ([StoreId], [StoreName], [FloorNumber], [SquareMeter], [Category], [IsActive], [CreatedAt], [UpdatedAt], [StoreCode], [LogoPath], [Description]) VALUES (1, N'Mavi', 0, CAST(400.00 AS Decimal(10, 2)), N'Giyim', 1, CAST(N'2026-01-09T11:36:53.927' AS DateTime), NULL, N'Z-01', NULL, NULL)
INSERT [dbo].[Stores] ([StoreId], [StoreName], [FloorNumber], [SquareMeter], [Category], [IsActive], [CreatedAt], [UpdatedAt], [StoreCode], [LogoPath], [Description]) VALUES (2, N'LC Waikiki', 1, CAST(800.00 AS Decimal(10, 2)), N'Giyim', 1, CAST(N'2026-01-09T11:36:53.927' AS DateTime), NULL, N'1-02', NULL, NULL)
INSERT [dbo].[Stores] ([StoreId], [StoreName], [FloorNumber], [SquareMeter], [Category], [IsActive], [CreatedAt], [UpdatedAt], [StoreCode], [LogoPath], [Description]) VALUES (3, N'Zara', 0, CAST(600.00 AS Decimal(10, 2)), N'Giyim', 1, CAST(N'2026-01-09T11:36:53.927' AS DateTime), NULL, N'Z-03', NULL, NULL)
INSERT [dbo].[Stores] ([StoreId], [StoreName], [FloorNumber], [SquareMeter], [Category], [IsActive], [CreatedAt], [UpdatedAt], [StoreCode], [LogoPath], [Description]) VALUES (4, N'Boyner', 2, CAST(1200.00 AS Decimal(10, 2)), N'Çok Katlı', 1, CAST(N'2026-01-09T11:36:53.927' AS DateTime), NULL, N'2-04', NULL, NULL)
INSERT [dbo].[Stores] ([StoreId], [StoreName], [FloorNumber], [SquareMeter], [Category], [IsActive], [CreatedAt], [UpdatedAt], [StoreCode], [LogoPath], [Description]) VALUES (5, N'Teknosa', 1, CAST(300.00 AS Decimal(10, 2)), N'Teknoloji', 1, CAST(N'2026-01-09T11:36:53.927' AS DateTime), NULL, N'1-05', NULL, NULL)
INSERT [dbo].[Stores] ([StoreId], [StoreName], [FloorNumber], [SquareMeter], [Category], [IsActive], [CreatedAt], [UpdatedAt], [StoreCode], [LogoPath], [Description]) VALUES (6, N'MediaMarkt', 0, CAST(1000.00 AS Decimal(10, 2)), N'Teknoloji', 1, CAST(N'2026-01-09T11:36:53.927' AS DateTime), NULL, N'Z-06', NULL, NULL)
INSERT [dbo].[Stores] ([StoreId], [StoreName], [FloorNumber], [SquareMeter], [Category], [IsActive], [CreatedAt], [UpdatedAt], [StoreCode], [LogoPath], [Description]) VALUES (7, N'Starbucks', 0, CAST(150.00 AS Decimal(10, 2)), N'Yeme-İçme', 1, CAST(N'2026-01-09T11:36:53.927' AS DateTime), NULL, N'Z-07', NULL, NULL)
INSERT [dbo].[Stores] ([StoreId], [StoreName], [FloorNumber], [SquareMeter], [Category], [IsActive], [CreatedAt], [UpdatedAt], [StoreCode], [LogoPath], [Description]) VALUES (8, N'Mado', 3, CAST(200.00 AS Decimal(10, 2)), N'Yeme-İçme', 1, CAST(N'2026-01-09T11:36:53.927' AS DateTime), NULL, N'3-08', NULL, NULL)
INSERT [dbo].[Stores] ([StoreId], [StoreName], [FloorNumber], [SquareMeter], [Category], [IsActive], [CreatedAt], [UpdatedAt], [StoreCode], [LogoPath], [Description]) VALUES (9, N'Burger King', 2, CAST(100.00 AS Decimal(10, 2)), N'Yeme-İçme', 1, CAST(N'2026-01-09T11:36:53.927' AS DateTime), NULL, N'2-09', NULL, NULL)
INSERT [dbo].[Stores] ([StoreId], [StoreName], [FloorNumber], [SquareMeter], [Category], [IsActive], [CreatedAt], [UpdatedAt], [StoreCode], [LogoPath], [Description]) VALUES (10, N'Eczane', 0, CAST(50.00 AS Decimal(10, 2)), N'Sağlık', 1, CAST(N'2026-01-09T11:36:53.927' AS DateTime), NULL, N'Z-10', NULL, NULL)
INSERT [dbo].[Stores] ([StoreId], [StoreName], [FloorNumber], [SquareMeter], [Category], [IsActive], [CreatedAt], [UpdatedAt], [StoreCode], [LogoPath], [Description]) VALUES (1001, N'Boş Mağaza (Zemin)', 0, CAST(180.00 AS Decimal(10, 2)), N'Kiralık', 1, CAST(N'2026-12-30T18:47:36.383' AS DateTime), NULL, N'Z-01', NULL, NULL)
INSERT [dbo].[Stores] ([StoreId], [StoreName], [FloorNumber], [SquareMeter], [Category], [IsActive], [CreatedAt], [UpdatedAt], [StoreCode], [LogoPath], [Description]) VALUES (1002, N'Boş Mağaza (2. Kat)', 2, CAST(240.00 AS Decimal(10, 2)), N'Kiralık', 1, CAST(N'2026-12-30T18:47:36.383' AS DateTime), NULL, N'2-02', NULL, NULL)
SET IDENTITY_INSERT [dbo].[Stores] OFF
SET IDENTITY_INSERT [dbo].[Tasks] ON 

INSERT [dbo].[Tasks] ([TaskId], [EmployeeId], [Title], [Description], [IsCompleted], [AssignedAt], [CompletedAt]) VALUES (1, 24, N'Klima filtrelerini değiştir', N'2. kat koridor', 0, CAST(N'2026-12-28T18:47:37.240' AS DateTime), NULL)
INSERT [dbo].[Tasks] ([TaskId], [EmployeeId], [Title], [Description], [IsCompleted], [AssignedAt], [CompletedAt]) VALUES (2, 1001, N'Gece devriye planını hazırla', N'Haftalık devriye çizelgesi', 0, CAST(N'2026-12-29T18:47:37.240' AS DateTime), NULL)
INSERT [dbo].[Tasks] ([TaskId], [EmployeeId], [Title], [Description], [IsCompleted], [AssignedAt], [CompletedAt]) VALUES (3, 1001, N'Kamera kayıtlarını kontrol et', N'Otopark B katı', 1, CAST(N'2026-12-26T18:47:37.240' AS DateTime), CAST(N'2026-12-27T18:47:37.240' AS DateTime))
INSERT [dbo].[Tasks] ([TaskId], [EmployeeId], [Title], [Description], [IsCompleted], [AssignedAt], [CompletedAt]) VALUES (4, 1002, N'Yemek katı genel temizliği', N'Kapanış sonrası yapılacak', 0, CAST(N'2026-12-29T18:47:37.240' AS DateTime), NULL)
SET IDENTITY_INSERT [dbo].[Tasks] OFF
SET IDENTITY_INSERT [dbo].[Tenants] ON 

INSERT [dbo].[Tenants] ([TenantId], [StoreId], [UserId], [CompanyName], [ContactName], [ContactPhone], [Status], [TaxNumber], [TaxOffice], [Email]) VALUES (1, 1, NULL, N'Mavi Giyim A.Ş.', N'Ahmet Yılmaz', N'5559990001', 1, N'1234567890', NULL, N'info@mavi.com')
INSERT [dbo].[Tenants] ([TenantId], [StoreId], [UserId], [CompanyName], [ContactName], [ContactPhone], [Status], [TaxNumber], [TaxOffice], [Email]) VALUES (2, 2, NULL, N'LC Waikiki Mağazacılık', N'Zeynep Kaya', N'5559990002', 1, N'2234567890', NULL, N'info@lcw.com')
INSERT [dbo].[Tenants] ([TenantId], [StoreId], [UserId], [CompanyName], [ContactName], [ContactPhone], [Status], [TaxNumber], [TaxOffice], [Email]) VALUES (3, 3, NULL, N'Inditex Giyim', N'Mustafa Çelik', N'5559990003', 1, N'3234567890', NULL, N'info@zara.com')
INSERT [dbo].[Tenants] ([TenantId], [StoreId], [UserId], [CompanyName], [ContactName], [ContactPhone], [Status], [TaxNumber], [TaxOffice], [Email]) VALUES (4, 4, NULL, N'Boyner Büyük Mağazacılık', N'Ayşe Demir', N'5559990004', 1, N'4234567890', NULL, N'info@boyner.com')
INSERT [dbo].[Tenants] ([TenantId], [StoreId], [UserId], [CompanyName], [ContactName], [ContactPhone], [Status], [TaxNumber], [TaxOffice], [Email]) VALUES (5, 5, NULL, N'Teknosa A.Ş.', N'Mehmet Öz', N'5559990005', 1, N'5234567890', NULL, N'info@teknosa.com')
INSERT [dbo].[Tenants] ([TenantId], [StoreId], [UserId], [CompanyName], [ContactName], [ContactPhone], [Status], [TaxNumber], [TaxOffice], [Email]) VALUES (6, 6, NULL, N'MediaMarkt Turkey', N'Fatma Şahin', N'5559990006', 1, N'6234567890', NULL, N'info@media.com')
INSERT [dbo].[Tenants] ([TenantId], [StoreId], [UserId], [CompanyName], [ContactName], [ContactPhone], [Status], [TaxNumber], [TaxOffice], [Email]) VALUES (7, 7, NULL, N'Shaya Kahve', N'Canan Dağ', N'5559990007', 1, N'7234567890', NULL, N'info@sbux.com')
INSERT [dbo].[Tenants] ([TenantId], [StoreId], [UserId], [CompanyName], [ContactName], [ContactPhone], [Status], [TaxNumber], [TaxOffice], [Email]) VALUES (8, 8, NULL, N'Mado Dondurma', N'Murat Boz', N'5559990008', 1, N'8234567890', NULL, N'info@mado.com')
INSERT [dbo].[Tenants] ([TenantId], [StoreId], [UserId], [CompanyName], [ContactName], [ContactPhone], [Status], [TaxNumber], [TaxOffice], [Email]) VALUES (9, 9, NULL, N'TAB Gıda', N'Selin Yurt', N'5559990009', 1, N'9234567890', NULL, N'info@bk.com')
INSERT [dbo].[Tenants] ([TenantId], [StoreId], [UserId], [CompanyName], [ContactName], [ContactPhone], [Status], [TaxNumber], [TaxOffice], [Email]) VALUES (10, 10, NULL, N'Şifa Eczanesi', N'Kemal Sunal', N'5559990010', 1, N'0234567890', NULL, N'info@eczane.com')
SET IDENTITY_INSERT [dbo].[Tenants] OFF
SET IDENTITY_INSERT [dbo].[Turnovers] ON 

INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1, 1, CAST(N'2026-01-08' AS Date), CAST(45000.00 AS Decimal(18, 2)), CAST(N'2026-01-09T11:36:53.940' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (2, 7, CAST(N'2026-01-08' AS Date), CAST(15000.00 AS Decimal(18, 2)), CAST(N'2026-01-09T11:36:53.940' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1001, 1, CAST(N'2026-12-29' AS Date), CAST(24700.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1002, 1, CAST(N'2026-12-28' AS Date), CAST(24440.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1003, 1, CAST(N'2026-12-27' AS Date), CAST(36270.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1004, 1, CAST(N'2026-12-26' AS Date), CAST(35880.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1005, 1, CAST(N'2026-12-25' AS Date), CAST(23660.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1006, 1, CAST(N'2026-12-24' AS Date), CAST(23400.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1007, 1, CAST(N'2026-12-23' AS Date), CAST(23140.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1008, 1, CAST(N'2026-12-22' AS Date), CAST(22880.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1009, 1, CAST(N'2026-12-21' AS Date), CAST(22620.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1010, 1, CAST(N'2026-12-20' AS Date), CAST(33540.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1011, 1, CAST(N'2026-12-19' AS Date), CAST(33150.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1012, 1, CAST(N'2026-12-18' AS Date), CAST(21840.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1013, 1, CAST(N'2026-12-17' AS Date), CAST(21580.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1014, 1, CAST(N'2026-12-16' AS Date), CAST(21320.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1015, 1, CAST(N'2026-12-15' AS Date), CAST(21060.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1016, 1, CAST(N'2026-12-14' AS Date), CAST(20800.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1017, 1, CAST(N'2026-12-13' AS Date), CAST(43290.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1018, 1, CAST(N'2026-12-12' AS Date), CAST(42900.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1019, 1, CAST(N'2026-12-11' AS Date), CAST(28340.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1020, 1, CAST(N'2026-12-10' AS Date), CAST(28080.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1021, 1, CAST(N'2026-12-09' AS Date), CAST(27820.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1022, 1, CAST(N'2026-12-08' AS Date), CAST(27560.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1023, 1, CAST(N'2026-12-07' AS Date), CAST(27300.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1024, 1, CAST(N'2026-12-06' AS Date), CAST(40560.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1025, 1, CAST(N'2026-12-05' AS Date), CAST(40170.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1026, 1, CAST(N'2026-12-04' AS Date), CAST(26520.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1027, 1, CAST(N'2026-12-03' AS Date), CAST(26260.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1028, 1, CAST(N'2026-12-02' AS Date), CAST(26000.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1029, 1, CAST(N'2026-12-01' AS Date), CAST(25740.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1030, 1, CAST(N'2026-11-30' AS Date), CAST(25480.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1031, 2, CAST(N'2026-12-29' AS Date), CAST(52360.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1032, 2, CAST(N'2026-12-28' AS Date), CAST(51920.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1033, 2, CAST(N'2026-12-27' AS Date), CAST(77220.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1034, 2, CAST(N'2026-12-26' AS Date), CAST(76560.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1035, 2, CAST(N'2026-12-25' AS Date), CAST(50600.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1036, 2, CAST(N'2026-12-24' AS Date), CAST(50160.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1037, 2, CAST(N'2026-12-23' AS Date), CAST(49720.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1038, 2, CAST(N'2026-12-22' AS Date), CAST(49280.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1039, 2, CAST(N'2026-12-21' AS Date), CAST(48840.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1040, 2, CAST(N'2026-12-20' AS Date), CAST(72600.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1041, 2, CAST(N'2026-12-19' AS Date), CAST(71940.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1042, 2, CAST(N'2026-12-18' AS Date), CAST(47520.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1043, 2, CAST(N'2026-12-17' AS Date), CAST(47080.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1044, 2, CAST(N'2026-12-16' AS Date), CAST(46640.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1045, 2, CAST(N'2026-12-15' AS Date), CAST(46200.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1046, 2, CAST(N'2026-12-14' AS Date), CAST(45760.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1047, 2, CAST(N'2026-12-13' AS Date), CAST(57420.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1048, 2, CAST(N'2026-12-12' AS Date), CAST(56760.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1049, 2, CAST(N'2026-12-11' AS Date), CAST(37400.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1050, 2, CAST(N'2026-12-10' AS Date), CAST(36960.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1051, 2, CAST(N'2026-12-09' AS Date), CAST(36520.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1052, 2, CAST(N'2026-12-08' AS Date), CAST(36080.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1053, 2, CAST(N'2026-12-07' AS Date), CAST(35640.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1054, 2, CAST(N'2026-12-06' AS Date), CAST(52800.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1055, 2, CAST(N'2026-12-05' AS Date), CAST(78540.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1056, 2, CAST(N'2026-12-04' AS Date), CAST(51920.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1057, 2, CAST(N'2026-12-03' AS Date), CAST(51480.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1058, 2, CAST(N'2026-12-02' AS Date), CAST(51040.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1059, 2, CAST(N'2026-12-01' AS Date), CAST(50600.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1060, 2, CAST(N'2026-11-30' AS Date), CAST(50160.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1061, 3, CAST(N'2026-12-29' AS Date), CAST(38850.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1062, 3, CAST(N'2026-12-28' AS Date), CAST(38500.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1063, 3, CAST(N'2026-12-27' AS Date), CAST(57225.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1064, 3, CAST(N'2026-12-26' AS Date), CAST(56700.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1065, 3, CAST(N'2026-12-25' AS Date), CAST(37450.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1066, 3, CAST(N'2026-12-24' AS Date), CAST(37100.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1067, 3, CAST(N'2026-12-23' AS Date), CAST(36750.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1068, 3, CAST(N'2026-12-22' AS Date), CAST(36400.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1069, 3, CAST(N'2026-12-21' AS Date), CAST(36050.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1070, 3, CAST(N'2026-12-20' AS Date), CAST(53550.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1071, 3, CAST(N'2026-12-19' AS Date), CAST(53025.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1072, 3, CAST(N'2026-12-18' AS Date), CAST(35000.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1073, 3, CAST(N'2026-12-17' AS Date), CAST(34650.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1074, 3, CAST(N'2026-12-16' AS Date), CAST(34300.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1075, 3, CAST(N'2026-12-15' AS Date), CAST(33950.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1076, 3, CAST(N'2026-12-14' AS Date), CAST(33600.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1077, 3, CAST(N'2026-12-13' AS Date), CAST(54075.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1078, 3, CAST(N'2026-12-12' AS Date), CAST(53550.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1079, 3, CAST(N'2026-12-11' AS Date), CAST(35350.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1080, 3, CAST(N'2026-12-10' AS Date), CAST(35000.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1081, 3, CAST(N'2026-12-09' AS Date), CAST(34650.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1082, 3, CAST(N'2026-12-08' AS Date), CAST(34300.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1083, 3, CAST(N'2026-12-07' AS Date), CAST(33950.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1084, 3, CAST(N'2026-12-06' AS Date), CAST(50400.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1085, 3, CAST(N'2026-12-05' AS Date), CAST(49875.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1086, 3, CAST(N'2026-12-04' AS Date), CAST(32900.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1087, 3, CAST(N'2026-12-03' AS Date), CAST(32550.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1088, 3, CAST(N'2026-12-02' AS Date), CAST(32200.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1089, 3, CAST(N'2026-12-01' AS Date), CAST(31850.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1090, 3, CAST(N'2026-11-30' AS Date), CAST(31500.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1091, 4, CAST(N'2026-12-29' AS Date), CAST(58900.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1092, 4, CAST(N'2026-12-28' AS Date), CAST(58280.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1093, 4, CAST(N'2026-12-27' AS Date), CAST(86490.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1094, 4, CAST(N'2026-12-26' AS Date), CAST(85560.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1095, 4, CAST(N'2026-12-25' AS Date), CAST(56420.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1096, 4, CAST(N'2026-12-24' AS Date), CAST(55800.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1097, 4, CAST(N'2026-12-23' AS Date), CAST(55180.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1098, 4, CAST(N'2026-12-22' AS Date), CAST(54560.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1099, 4, CAST(N'2026-12-21' AS Date), CAST(53940.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1100, 4, CAST(N'2026-12-20' AS Date), CAST(79980.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1101, 4, CAST(N'2026-12-19' AS Date), CAST(79050.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1102, 4, CAST(N'2026-12-18' AS Date), CAST(52080.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1103, 4, CAST(N'2026-12-17' AS Date), CAST(51460.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1104, 4, CAST(N'2026-12-16' AS Date), CAST(50840.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1105, 4, CAST(N'2026-12-15' AS Date), CAST(50220.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1106, 4, CAST(N'2026-12-14' AS Date), CAST(49600.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1107, 4, CAST(N'2026-12-13' AS Date), CAST(110670.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1108, 4, CAST(N'2026-12-12' AS Date), CAST(109740.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1109, 4, CAST(N'2026-12-11' AS Date), CAST(72540.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1110, 4, CAST(N'2026-12-10' AS Date), CAST(71920.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1111, 4, CAST(N'2026-12-09' AS Date), CAST(71300.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1112, 4, CAST(N'2026-12-08' AS Date), CAST(70680.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1113, 4, CAST(N'2026-12-07' AS Date), CAST(70060.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1114, 4, CAST(N'2026-12-06' AS Date), CAST(104160.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1115, 4, CAST(N'2026-12-05' AS Date), CAST(103230.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1116, 4, CAST(N'2026-12-04' AS Date), CAST(68200.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1117, 4, CAST(N'2026-12-03' AS Date), CAST(67580.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1118, 4, CAST(N'2026-12-02' AS Date), CAST(66960.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1119, 4, CAST(N'2026-12-01' AS Date), CAST(66340.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1120, 4, CAST(N'2026-11-30' AS Date), CAST(65720.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1121, 5, CAST(N'2026-12-29' AS Date), CAST(25585.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1122, 5, CAST(N'2026-12-28' AS Date), CAST(25370.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1123, 5, CAST(N'2026-12-27' AS Date), CAST(37733.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1124, 5, CAST(N'2026-12-26' AS Date), CAST(37410.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1125, 5, CAST(N'2026-12-25' AS Date), CAST(24725.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1126, 5, CAST(N'2026-12-24' AS Date), CAST(24510.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1127, 5, CAST(N'2026-12-23' AS Date), CAST(24295.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1128, 5, CAST(N'2026-12-22' AS Date), CAST(24080.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1129, 5, CAST(N'2026-12-21' AS Date), CAST(23865.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1130, 5, CAST(N'2026-12-20' AS Date), CAST(35475.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1131, 5, CAST(N'2026-12-19' AS Date), CAST(35153.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1132, 5, CAST(N'2026-12-18' AS Date), CAST(23220.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1133, 5, CAST(N'2026-12-17' AS Date), CAST(23005.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1134, 5, CAST(N'2026-12-16' AS Date), CAST(22790.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1135, 5, CAST(N'2026-12-15' AS Date), CAST(22575.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1136, 5, CAST(N'2026-12-14' AS Date), CAST(22360.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1137, 5, CAST(N'2026-12-13' AS Date), CAST(30638.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1138, 5, CAST(N'2026-12-12' AS Date), CAST(30315.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1139, 5, CAST(N'2026-12-11' AS Date), CAST(19995.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1140, 5, CAST(N'2026-12-10' AS Date), CAST(19780.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1141, 5, CAST(N'2026-12-09' AS Date), CAST(19565.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1142, 5, CAST(N'2026-12-08' AS Date), CAST(19350.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1143, 5, CAST(N'2026-12-07' AS Date), CAST(19135.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1144, 5, CAST(N'2026-12-06' AS Date), CAST(28380.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1145, 5, CAST(N'2026-12-05' AS Date), CAST(28058.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1146, 5, CAST(N'2026-12-04' AS Date), CAST(18490.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1147, 5, CAST(N'2026-12-03' AS Date), CAST(18275.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1148, 5, CAST(N'2026-12-02' AS Date), CAST(18060.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1149, 5, CAST(N'2026-12-01' AS Date), CAST(17845.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1150, 5, CAST(N'2026-11-30' AS Date), CAST(17630.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1151, 6, CAST(N'2026-12-29' AS Date), CAST(54590.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1152, 6, CAST(N'2026-12-28' AS Date), CAST(54060.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1153, 6, CAST(N'2026-12-27' AS Date), CAST(80295.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1154, 6, CAST(N'2026-12-26' AS Date), CAST(79500.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1155, 6, CAST(N'2026-12-25' AS Date), CAST(52470.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1156, 6, CAST(N'2026-12-24' AS Date), CAST(51940.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1157, 6, CAST(N'2026-12-23' AS Date), CAST(51410.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1158, 6, CAST(N'2026-12-22' AS Date), CAST(50880.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1159, 6, CAST(N'2026-12-21' AS Date), CAST(50350.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1160, 6, CAST(N'2026-12-20' AS Date), CAST(74730.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1161, 6, CAST(N'2026-12-19' AS Date), CAST(73935.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1162, 6, CAST(N'2026-12-18' AS Date), CAST(48760.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1163, 6, CAST(N'2026-12-17' AS Date), CAST(48230.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1164, 6, CAST(N'2026-12-16' AS Date), CAST(47700.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1165, 6, CAST(N'2026-12-15' AS Date), CAST(47170.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1166, 6, CAST(N'2026-12-14' AS Date), CAST(46640.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1167, 6, CAST(N'2026-12-13' AS Date), CAST(88245.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1168, 6, CAST(N'2026-12-12' AS Date), CAST(87450.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1169, 6, CAST(N'2026-12-11' AS Date), CAST(57770.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1170, 6, CAST(N'2026-12-10' AS Date), CAST(57240.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1171, 6, CAST(N'2026-12-09' AS Date), CAST(56710.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1172, 6, CAST(N'2026-12-08' AS Date), CAST(56180.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1173, 6, CAST(N'2026-12-07' AS Date), CAST(55650.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1174, 6, CAST(N'2026-12-06' AS Date), CAST(82680.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1175, 6, CAST(N'2026-12-05' AS Date), CAST(81885.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1176, 6, CAST(N'2026-12-04' AS Date), CAST(54060.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1177, 6, CAST(N'2026-12-03' AS Date), CAST(53530.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1178, 6, CAST(N'2026-12-02' AS Date), CAST(53000.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1179, 6, CAST(N'2026-12-01' AS Date), CAST(52470.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1180, 6, CAST(N'2026-11-30' AS Date), CAST(51940.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1181, 7, CAST(N'2026-12-29' AS Date), CAST(14013.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1182, 7, CAST(N'2026-12-28' AS Date), CAST(13865.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1183, 7, CAST(N'2026-12-27' AS Date), CAST(20576.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1184, 7, CAST(N'2026-12-26' AS Date), CAST(20355.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1185, 7, CAST(N'2026-12-25' AS Date), CAST(13423.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1186, 7, CAST(N'2026-12-24' AS Date), CAST(13275.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1187, 7, CAST(N'2026-12-23' AS Date), CAST(13128.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1188, 7, CAST(N'2026-12-22' AS Date), CAST(12980.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1189, 7, CAST(N'2026-12-21' AS Date), CAST(12833.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1190, 7, CAST(N'2026-12-20' AS Date), CAST(19028.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1191, 7, CAST(N'2026-12-19' AS Date), CAST(18806.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1192, 7, CAST(N'2026-12-18' AS Date), CAST(12390.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1193, 7, CAST(N'2026-12-17' AS Date), CAST(12243.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1194, 7, CAST(N'2026-12-16' AS Date), CAST(12095.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1195, 7, CAST(N'2026-12-15' AS Date), CAST(11948.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1196, 7, CAST(N'2026-12-14' AS Date), CAST(11800.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1197, 7, CAST(N'2026-12-13' AS Date), CAST(19249.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1198, 7, CAST(N'2026-12-12' AS Date), CAST(19028.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1199, 7, CAST(N'2026-12-11' AS Date), CAST(12538.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1200, 7, CAST(N'2026-12-10' AS Date), CAST(12390.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1201, 7, CAST(N'2026-12-09' AS Date), CAST(12243.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1202, 7, CAST(N'2026-12-08' AS Date), CAST(12095.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1203, 7, CAST(N'2026-12-07' AS Date), CAST(11948.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1204, 7, CAST(N'2026-12-06' AS Date), CAST(17700.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1205, 7, CAST(N'2026-12-05' AS Date), CAST(26329.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1206, 7, CAST(N'2026-12-04' AS Date), CAST(17405.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1207, 7, CAST(N'2026-12-03' AS Date), CAST(17258.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1208, 7, CAST(N'2026-12-02' AS Date), CAST(17110.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1209, 7, CAST(N'2026-12-01' AS Date), CAST(16963.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1210, 7, CAST(N'2026-11-30' AS Date), CAST(16815.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1211, 8, CAST(N'2026-12-29' AS Date), CAST(20230.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1212, 8, CAST(N'2026-12-28' AS Date), CAST(20060.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1213, 8, CAST(N'2026-12-27' AS Date), CAST(29835.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1214, 8, CAST(N'2026-12-26' AS Date), CAST(29580.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1215, 8, CAST(N'2026-12-25' AS Date), CAST(19550.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1216, 8, CAST(N'2026-12-24' AS Date), CAST(19380.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1217, 8, CAST(N'2026-12-23' AS Date), CAST(19210.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1218, 8, CAST(N'2026-12-22' AS Date), CAST(19040.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1219, 8, CAST(N'2026-12-21' AS Date), CAST(18870.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1220, 8, CAST(N'2026-12-20' AS Date), CAST(28050.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1221, 8, CAST(N'2026-12-19' AS Date), CAST(27795.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1222, 8, CAST(N'2026-12-18' AS Date), CAST(18360.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1223, 8, CAST(N'2026-12-17' AS Date), CAST(18190.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1224, 8, CAST(N'2026-12-16' AS Date), CAST(18020.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1225, 8, CAST(N'2026-12-15' AS Date), CAST(17850.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1226, 8, CAST(N'2026-12-14' AS Date), CAST(17680.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1227, 8, CAST(N'2026-12-13' AS Date), CAST(26265.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1228, 8, CAST(N'2026-12-12' AS Date), CAST(26010.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1229, 8, CAST(N'2026-12-11' AS Date), CAST(17170.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1230, 8, CAST(N'2026-12-10' AS Date), CAST(17000.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1231, 8, CAST(N'2026-12-09' AS Date), CAST(16830.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1232, 8, CAST(N'2026-12-08' AS Date), CAST(16660.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1233, 8, CAST(N'2026-12-07' AS Date), CAST(16490.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1234, 8, CAST(N'2026-12-06' AS Date), CAST(24480.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1235, 8, CAST(N'2026-12-05' AS Date), CAST(24225.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1236, 8, CAST(N'2026-12-04' AS Date), CAST(15980.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1237, 8, CAST(N'2026-12-03' AS Date), CAST(15810.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1238, 8, CAST(N'2026-12-02' AS Date), CAST(15640.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1239, 8, CAST(N'2026-12-01' AS Date), CAST(15470.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1240, 8, CAST(N'2026-11-30' AS Date), CAST(15300.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1241, 9, CAST(N'2026-12-29' AS Date), CAST(12875.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1242, 9, CAST(N'2026-12-28' AS Date), CAST(12750.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1243, 9, CAST(N'2026-12-27' AS Date), CAST(18938.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1244, 9, CAST(N'2026-12-26' AS Date), CAST(18750.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1245, 9, CAST(N'2026-12-25' AS Date), CAST(12375.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1246, 9, CAST(N'2026-12-24' AS Date), CAST(12250.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1247, 9, CAST(N'2026-12-23' AS Date), CAST(12125.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1248, 9, CAST(N'2026-12-22' AS Date), CAST(12000.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1249, 9, CAST(N'2026-12-21' AS Date), CAST(11875.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1250, 9, CAST(N'2026-12-20' AS Date), CAST(17625.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1251, 9, CAST(N'2026-12-19' AS Date), CAST(17438.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1252, 9, CAST(N'2026-12-18' AS Date), CAST(11500.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1253, 9, CAST(N'2026-12-17' AS Date), CAST(11375.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1254, 9, CAST(N'2026-12-16' AS Date), CAST(11250.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1255, 9, CAST(N'2026-12-15' AS Date), CAST(11125.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1256, 9, CAST(N'2026-12-14' AS Date), CAST(11000.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1257, 9, CAST(N'2026-12-13' AS Date), CAST(22313.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1258, 9, CAST(N'2026-12-12' AS Date), CAST(22125.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1259, 9, CAST(N'2026-12-11' AS Date), CAST(14625.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1260, 9, CAST(N'2026-12-10' AS Date), CAST(14500.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1261, 9, CAST(N'2026-12-09' AS Date), CAST(14375.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1262, 9, CAST(N'2026-12-08' AS Date), CAST(14250.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1263, 9, CAST(N'2026-12-07' AS Date), CAST(14125.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1264, 9, CAST(N'2026-12-06' AS Date), CAST(21000.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1265, 9, CAST(N'2026-12-05' AS Date), CAST(20813.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1266, 9, CAST(N'2026-12-04' AS Date), CAST(13750.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1267, 9, CAST(N'2026-12-03' AS Date), CAST(13625.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1268, 9, CAST(N'2026-12-02' AS Date), CAST(13500.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1269, 9, CAST(N'2026-12-01' AS Date), CAST(13375.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1270, 9, CAST(N'2026-11-30' AS Date), CAST(13250.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1271, 10, CAST(N'2026-12-29' AS Date), CAST(8918.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1272, 10, CAST(N'2026-12-28' AS Date), CAST(8815.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1273, 10, CAST(N'2026-12-27' AS Date), CAST(13069.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1274, 10, CAST(N'2026-12-26' AS Date), CAST(12915.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1275, 10, CAST(N'2026-12-25' AS Date), CAST(8508.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1276, 10, CAST(N'2026-12-24' AS Date), CAST(8405.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1277, 10, CAST(N'2026-12-23' AS Date), CAST(8303.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1278, 10, CAST(N'2026-12-22' AS Date), CAST(8200.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1279, 10, CAST(N'2026-12-21' AS Date), CAST(12198.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1280, 10, CAST(N'2026-12-20' AS Date), CAST(18143.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1281, 10, CAST(N'2026-12-19' AS Date), CAST(17989.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1282, 10, CAST(N'2026-12-18' AS Date), CAST(11890.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1283, 10, CAST(N'2026-12-17' AS Date), CAST(11788.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1284, 10, CAST(N'2026-12-16' AS Date), CAST(11685.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1285, 10, CAST(N'2026-12-15' AS Date), CAST(11583.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1286, 10, CAST(N'2026-12-14' AS Date), CAST(11480.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1287, 10, CAST(N'2026-12-13' AS Date), CAST(14606.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1288, 10, CAST(N'2026-12-12' AS Date), CAST(14453.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1289, 10, CAST(N'2026-12-11' AS Date), CAST(9533.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1290, 10, CAST(N'2026-12-10' AS Date), CAST(9430.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1291, 10, CAST(N'2026-12-09' AS Date), CAST(9328.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1292, 10, CAST(N'2026-12-08' AS Date), CAST(9225.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1293, 10, CAST(N'2026-12-07' AS Date), CAST(9123.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1294, 10, CAST(N'2026-12-06' AS Date), CAST(13530.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1295, 10, CAST(N'2026-12-05' AS Date), CAST(13376.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1296, 10, CAST(N'2026-12-04' AS Date), CAST(8815.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1297, 10, CAST(N'2026-12-03' AS Date), CAST(8713.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1298, 10, CAST(N'2026-12-02' AS Date), CAST(8610.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1299, 10, CAST(N'2026-12-01' AS Date), CAST(8508.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1300, 10, CAST(N'2026-11-30' AS Date), CAST(8405.00 AS Decimal(18, 2)), CAST(N'2026-12-30T18:47:36.737' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1301, 1, CAST(N'2026-11-29' AS Date), CAST(37830.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1302, 1, CAST(N'2026-11-28' AS Date), CAST(37440.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1303, 1, CAST(N'2026-11-27' AS Date), CAST(22620.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1304, 1, CAST(N'2026-11-26' AS Date), CAST(22360.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1305, 1, CAST(N'2026-11-25' AS Date), CAST(22100.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1306, 1, CAST(N'2026-11-24' AS Date), CAST(21840.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1307, 1, CAST(N'2026-11-23' AS Date), CAST(21580.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1308, 1, CAST(N'2026-11-22' AS Date), CAST(31980.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1309, 1, CAST(N'2026-11-21' AS Date), CAST(31590.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1310, 1, CAST(N'2026-11-20' AS Date), CAST(20800.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1311, 1, CAST(N'2026-11-19' AS Date), CAST(30940.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1312, 1, CAST(N'2026-11-18' AS Date), CAST(30680.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1313, 1, CAST(N'2026-11-17' AS Date), CAST(30420.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1314, 1, CAST(N'2026-11-16' AS Date), CAST(30160.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1315, 1, CAST(N'2026-11-15' AS Date), CAST(44850.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1316, 1, CAST(N'2026-11-14' AS Date), CAST(44460.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1317, 1, CAST(N'2026-11-13' AS Date), CAST(29380.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1318, 1, CAST(N'2026-11-12' AS Date), CAST(29120.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1319, 1, CAST(N'2026-11-11' AS Date), CAST(28860.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1320, 1, CAST(N'2026-11-10' AS Date), CAST(28600.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1321, 1, CAST(N'2026-11-09' AS Date), CAST(28340.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1322, 1, CAST(N'2026-11-08' AS Date), CAST(42120.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1323, 1, CAST(N'2026-11-07' AS Date), CAST(41730.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1324, 1, CAST(N'2026-11-06' AS Date), CAST(27560.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1325, 1, CAST(N'2026-11-05' AS Date), CAST(27300.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1326, 1, CAST(N'2026-11-04' AS Date), CAST(27040.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1327, 1, CAST(N'2026-11-03' AS Date), CAST(26780.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1328, 1, CAST(N'2026-11-02' AS Date), CAST(26520.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1329, 1, CAST(N'2026-11-01' AS Date), CAST(39390.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1330, 1, CAST(N'2026-10-31' AS Date), CAST(39000.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1331, 2, CAST(N'2026-11-29' AS Date), CAST(74580.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1332, 2, CAST(N'2026-11-28' AS Date), CAST(73920.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1333, 2, CAST(N'2026-11-27' AS Date), CAST(48840.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1334, 2, CAST(N'2026-11-26' AS Date), CAST(48400.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1335, 2, CAST(N'2026-11-25' AS Date), CAST(47960.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1336, 2, CAST(N'2026-11-24' AS Date), CAST(47520.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1337, 2, CAST(N'2026-11-23' AS Date), CAST(47080.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1338, 2, CAST(N'2026-11-22' AS Date), CAST(69960.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1339, 2, CAST(N'2026-11-21' AS Date), CAST(69300.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1340, 2, CAST(N'2026-11-20' AS Date), CAST(45760.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1341, 2, CAST(N'2026-11-19' AS Date), CAST(45320.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1342, 2, CAST(N'2026-11-18' AS Date), CAST(44880.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1343, 2, CAST(N'2026-11-17' AS Date), CAST(44440.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1344, 2, CAST(N'2026-11-16' AS Date), CAST(44000.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1345, 2, CAST(N'2026-11-15' AS Date), CAST(65340.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1346, 2, CAST(N'2026-11-14' AS Date), CAST(64680.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1347, 2, CAST(N'2026-11-13' AS Date), CAST(42680.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1348, 2, CAST(N'2026-11-12' AS Date), CAST(42240.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1349, 2, CAST(N'2026-11-11' AS Date), CAST(52360.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1350, 2, CAST(N'2026-11-10' AS Date), CAST(51920.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1351, 2, CAST(N'2026-11-09' AS Date), CAST(51480.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1352, 2, CAST(N'2026-11-08' AS Date), CAST(76560.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1353, 2, CAST(N'2026-11-07' AS Date), CAST(75900.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1354, 2, CAST(N'2026-11-06' AS Date), CAST(50160.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1355, 2, CAST(N'2026-11-05' AS Date), CAST(49720.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1356, 2, CAST(N'2026-11-04' AS Date), CAST(49280.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1357, 2, CAST(N'2026-11-03' AS Date), CAST(48840.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1358, 2, CAST(N'2026-11-02' AS Date), CAST(48400.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1359, 2, CAST(N'2026-11-01' AS Date), CAST(71940.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1360, 2, CAST(N'2026-10-31' AS Date), CAST(71280.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1361, 3, CAST(N'2026-11-29' AS Date), CAST(46725.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1362, 3, CAST(N'2026-11-28' AS Date), CAST(46200.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1363, 3, CAST(N'2026-11-27' AS Date), CAST(41650.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1364, 3, CAST(N'2026-11-26' AS Date), CAST(41300.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1365, 3, CAST(N'2026-11-25' AS Date), CAST(40950.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1366, 3, CAST(N'2026-11-24' AS Date), CAST(40600.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1367, 3, CAST(N'2026-11-23' AS Date), CAST(40250.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1368, 3, CAST(N'2026-11-22' AS Date), CAST(59850.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1369, 3, CAST(N'2026-11-21' AS Date), CAST(59325.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1370, 3, CAST(N'2026-11-20' AS Date), CAST(39200.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1371, 3, CAST(N'2026-11-19' AS Date), CAST(38850.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1372, 3, CAST(N'2026-11-18' AS Date), CAST(38500.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1373, 3, CAST(N'2026-11-17' AS Date), CAST(38150.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1374, 3, CAST(N'2026-11-16' AS Date), CAST(37800.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1375, 3, CAST(N'2026-11-15' AS Date), CAST(56175.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1376, 3, CAST(N'2026-11-14' AS Date), CAST(55650.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1377, 3, CAST(N'2026-11-13' AS Date), CAST(36750.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1378, 3, CAST(N'2026-11-12' AS Date), CAST(36400.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1379, 3, CAST(N'2026-11-11' AS Date), CAST(30450.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1380, 3, CAST(N'2026-11-10' AS Date), CAST(30100.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1381, 3, CAST(N'2026-11-09' AS Date), CAST(29750.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1382, 3, CAST(N'2026-11-08' AS Date), CAST(44100.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1383, 3, CAST(N'2026-11-07' AS Date), CAST(43575.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1384, 3, CAST(N'2026-11-06' AS Date), CAST(28700.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1385, 3, CAST(N'2026-11-05' AS Date), CAST(28350.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1386, 3, CAST(N'2026-11-04' AS Date), CAST(28000.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1387, 3, CAST(N'2026-11-03' AS Date), CAST(41650.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1388, 3, CAST(N'2026-11-02' AS Date), CAST(41300.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1389, 3, CAST(N'2026-11-01' AS Date), CAST(61425.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1390, 3, CAST(N'2026-10-31' AS Date), CAST(60900.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1391, 4, CAST(N'2026-11-29' AS Date), CAST(97650.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1392, 4, CAST(N'2026-11-28' AS Date), CAST(96720.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1393, 4, CAST(N'2026-11-27' AS Date), CAST(63860.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1394, 4, CAST(N'2026-11-26' AS Date), CAST(63240.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1395, 4, CAST(N'2026-11-25' AS Date), CAST(62620.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1396, 4, CAST(N'2026-11-24' AS Date), CAST(62000.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1397, 4, CAST(N'2026-11-23' AS Date), CAST(61380.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1398, 4, CAST(N'2026-11-22' AS Date), CAST(91140.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1399, 4, CAST(N'2026-11-21' AS Date), CAST(90210.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1400, 4, CAST(N'2026-11-20' AS Date), CAST(59520.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1401, 4, CAST(N'2026-11-19' AS Date), CAST(58900.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1402, 4, CAST(N'2026-11-18' AS Date), CAST(58280.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1403, 4, CAST(N'2026-11-17' AS Date), CAST(57660.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1404, 4, CAST(N'2026-11-16' AS Date), CAST(57040.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1405, 4, CAST(N'2026-11-15' AS Date), CAST(84630.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1406, 4, CAST(N'2026-11-14' AS Date), CAST(83700.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1407, 4, CAST(N'2026-11-13' AS Date), CAST(55180.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1408, 4, CAST(N'2026-11-12' AS Date), CAST(54560.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1409, 4, CAST(N'2026-11-11' AS Date), CAST(58900.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1410, 4, CAST(N'2026-11-10' AS Date), CAST(58280.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1411, 4, CAST(N'2026-11-09' AS Date), CAST(57660.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1412, 4, CAST(N'2026-11-08' AS Date), CAST(85560.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1413, 4, CAST(N'2026-11-07' AS Date), CAST(84630.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1414, 4, CAST(N'2026-11-06' AS Date), CAST(55800.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1415, 4, CAST(N'2026-11-05' AS Date), CAST(55180.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1416, 4, CAST(N'2026-11-04' AS Date), CAST(54560.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1417, 4, CAST(N'2026-11-03' AS Date), CAST(53940.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1418, 4, CAST(N'2026-11-02' AS Date), CAST(53320.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1419, 4, CAST(N'2026-11-01' AS Date), CAST(79050.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1420, 4, CAST(N'2026-10-31' AS Date), CAST(78120.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1421, 5, CAST(N'2026-11-29' AS Date), CAST(26123.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1422, 5, CAST(N'2026-11-28' AS Date), CAST(25800.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1423, 5, CAST(N'2026-11-27' AS Date), CAST(23865.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1424, 5, CAST(N'2026-11-26' AS Date), CAST(23650.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1425, 5, CAST(N'2026-11-25' AS Date), CAST(23435.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1426, 5, CAST(N'2026-11-24' AS Date), CAST(23220.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1427, 5, CAST(N'2026-11-23' AS Date), CAST(23005.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1428, 5, CAST(N'2026-11-22' AS Date), CAST(34185.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1429, 5, CAST(N'2026-11-21' AS Date), CAST(33863.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1430, 5, CAST(N'2026-11-20' AS Date), CAST(22360.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1431, 5, CAST(N'2026-11-19' AS Date), CAST(22145.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1432, 5, CAST(N'2026-11-18' AS Date), CAST(21930.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1433, 5, CAST(N'2026-11-17' AS Date), CAST(21715.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1434, 5, CAST(N'2026-11-16' AS Date), CAST(21500.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1435, 5, CAST(N'2026-11-15' AS Date), CAST(31928.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1436, 5, CAST(N'2026-11-14' AS Date), CAST(31605.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1437, 5, CAST(N'2026-11-13' AS Date), CAST(20855.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1438, 5, CAST(N'2026-11-12' AS Date), CAST(20640.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1439, 5, CAST(N'2026-11-11' AS Date), CAST(22145.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1440, 5, CAST(N'2026-11-10' AS Date), CAST(21930.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1441, 5, CAST(N'2026-11-09' AS Date), CAST(21715.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1442, 5, CAST(N'2026-11-08' AS Date), CAST(32250.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1443, 5, CAST(N'2026-11-07' AS Date), CAST(31928.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1444, 5, CAST(N'2026-11-06' AS Date), CAST(21070.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1445, 5, CAST(N'2026-11-05' AS Date), CAST(20855.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1446, 5, CAST(N'2026-11-04' AS Date), CAST(20640.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1447, 5, CAST(N'2026-11-03' AS Date), CAST(20425.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1448, 5, CAST(N'2026-11-02' AS Date), CAST(20210.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1449, 5, CAST(N'2026-11-01' AS Date), CAST(29993.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1450, 5, CAST(N'2026-10-31' AS Date), CAST(29670.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1451, 6, CAST(N'2026-11-29' AS Date), CAST(77115.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1452, 6, CAST(N'2026-11-28' AS Date), CAST(76320.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1453, 6, CAST(N'2026-11-27' AS Date), CAST(50350.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1454, 6, CAST(N'2026-11-26' AS Date), CAST(49820.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1455, 6, CAST(N'2026-11-25' AS Date), CAST(49290.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1456, 6, CAST(N'2026-11-24' AS Date), CAST(48760.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1457, 6, CAST(N'2026-11-23' AS Date), CAST(48230.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1458, 6, CAST(N'2026-11-22' AS Date), CAST(71550.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1459, 6, CAST(N'2026-11-21' AS Date), CAST(70755.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1460, 6, CAST(N'2026-11-20' AS Date), CAST(46640.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1461, 6, CAST(N'2026-11-19' AS Date), CAST(46110.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1462, 6, CAST(N'2026-11-18' AS Date), CAST(45580.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1463, 6, CAST(N'2026-11-17' AS Date), CAST(45050.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1464, 6, CAST(N'2026-11-16' AS Date), CAST(44520.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1465, 6, CAST(N'2026-11-15' AS Date), CAST(65985.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1466, 6, CAST(N'2026-11-14' AS Date), CAST(65190.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1467, 6, CAST(N'2026-11-13' AS Date), CAST(42930.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1468, 6, CAST(N'2026-11-12' AS Date), CAST(42400.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1469, 6, CAST(N'2026-11-11' AS Date), CAST(58830.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1470, 6, CAST(N'2026-11-10' AS Date), CAST(58300.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1471, 6, CAST(N'2026-11-09' AS Date), CAST(57770.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1472, 6, CAST(N'2026-11-08' AS Date), CAST(85860.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1473, 6, CAST(N'2026-11-07' AS Date), CAST(85065.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1474, 6, CAST(N'2026-11-06' AS Date), CAST(56180.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1475, 6, CAST(N'2026-11-05' AS Date), CAST(55650.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1476, 6, CAST(N'2026-11-04' AS Date), CAST(55120.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1477, 6, CAST(N'2026-11-03' AS Date), CAST(54590.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1478, 6, CAST(N'2026-11-02' AS Date), CAST(54060.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1479, 6, CAST(N'2026-11-01' AS Date), CAST(80295.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1480, 6, CAST(N'2026-10-31' AS Date), CAST(79500.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1481, 7, CAST(N'2026-11-29' AS Date), CAST(25001.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1482, 7, CAST(N'2026-11-28' AS Date), CAST(24780.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1483, 7, CAST(N'2026-11-27' AS Date), CAST(15193.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1484, 7, CAST(N'2026-11-26' AS Date), CAST(15045.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1485, 7, CAST(N'2026-11-25' AS Date), CAST(14898.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1486, 7, CAST(N'2026-11-24' AS Date), CAST(14750.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1487, 7, CAST(N'2026-11-23' AS Date), CAST(14603.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1488, 7, CAST(N'2026-11-22' AS Date), CAST(21683.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1489, 7, CAST(N'2026-11-21' AS Date), CAST(21461.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1490, 7, CAST(N'2026-11-20' AS Date), CAST(14160.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1491, 7, CAST(N'2026-11-19' AS Date), CAST(14013.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1492, 7, CAST(N'2026-11-18' AS Date), CAST(13865.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1493, 7, CAST(N'2026-11-17' AS Date), CAST(13718.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1494, 7, CAST(N'2026-11-16' AS Date), CAST(13570.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1495, 7, CAST(N'2026-11-15' AS Date), CAST(20134.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1496, 7, CAST(N'2026-11-14' AS Date), CAST(19913.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1497, 7, CAST(N'2026-11-13' AS Date), CAST(13128.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1498, 7, CAST(N'2026-11-12' AS Date), CAST(12980.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1499, 7, CAST(N'2026-11-11' AS Date), CAST(17553.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1500, 7, CAST(N'2026-11-10' AS Date), CAST(17405.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1501, 7, CAST(N'2026-11-09' AS Date), CAST(17258.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1502, 7, CAST(N'2026-11-08' AS Date), CAST(25665.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1503, 7, CAST(N'2026-11-07' AS Date), CAST(25444.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1504, 7, CAST(N'2026-11-06' AS Date), CAST(16815.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1505, 7, CAST(N'2026-11-05' AS Date), CAST(16668.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1506, 7, CAST(N'2026-11-04' AS Date), CAST(16520.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1507, 7, CAST(N'2026-11-03' AS Date), CAST(16373.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1508, 7, CAST(N'2026-11-02' AS Date), CAST(16225.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1509, 7, CAST(N'2026-11-01' AS Date), CAST(24116.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1510, 7, CAST(N'2026-10-31' AS Date), CAST(23895.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1511, 8, CAST(N'2026-11-29' AS Date), CAST(22695.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1512, 8, CAST(N'2026-11-28' AS Date), CAST(22440.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1513, 8, CAST(N'2026-11-27' AS Date), CAST(14790.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1514, 8, CAST(N'2026-11-26' AS Date), CAST(14620.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1515, 8, CAST(N'2026-11-25' AS Date), CAST(14450.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1516, 8, CAST(N'2026-11-24' AS Date), CAST(14280.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1517, 8, CAST(N'2026-11-23' AS Date), CAST(14110.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1518, 8, CAST(N'2026-11-22' AS Date), CAST(20910.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1519, 8, CAST(N'2026-11-21' AS Date), CAST(20655.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1520, 8, CAST(N'2026-11-20' AS Date), CAST(13600.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1521, 8, CAST(N'2026-11-19' AS Date), CAST(20230.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1522, 8, CAST(N'2026-11-18' AS Date), CAST(20060.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1523, 8, CAST(N'2026-11-17' AS Date), CAST(19890.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1524, 8, CAST(N'2026-11-16' AS Date), CAST(19720.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1525, 8, CAST(N'2026-11-15' AS Date), CAST(29325.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1526, 8, CAST(N'2026-11-14' AS Date), CAST(29070.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1527, 8, CAST(N'2026-11-13' AS Date), CAST(19210.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1528, 8, CAST(N'2026-11-12' AS Date), CAST(19040.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1529, 8, CAST(N'2026-11-11' AS Date), CAST(14790.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1530, 8, CAST(N'2026-11-10' AS Date), CAST(14620.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1531, 8, CAST(N'2026-11-09' AS Date), CAST(14450.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1532, 8, CAST(N'2026-11-08' AS Date), CAST(21420.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1533, 8, CAST(N'2026-11-07' AS Date), CAST(21165.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1534, 8, CAST(N'2026-11-06' AS Date), CAST(13940.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1535, 8, CAST(N'2026-11-05' AS Date), CAST(13770.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1536, 8, CAST(N'2026-11-04' AS Date), CAST(13600.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1537, 8, CAST(N'2026-11-03' AS Date), CAST(20230.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1538, 8, CAST(N'2026-11-02' AS Date), CAST(20060.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1539, 8, CAST(N'2026-11-01' AS Date), CAST(29835.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1540, 8, CAST(N'2026-10-31' AS Date), CAST(29580.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1541, 9, CAST(N'2026-11-29' AS Date), CAST(19688.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1542, 9, CAST(N'2026-11-28' AS Date), CAST(19500.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1543, 9, CAST(N'2026-11-27' AS Date), CAST(11875.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1544, 9, CAST(N'2026-11-26' AS Date), CAST(11750.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1545, 9, CAST(N'2026-11-25' AS Date), CAST(11625.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1546, 9, CAST(N'2026-11-24' AS Date), CAST(11500.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1547, 9, CAST(N'2026-11-23' AS Date), CAST(11375.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1548, 9, CAST(N'2026-11-22' AS Date), CAST(16875.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1549, 9, CAST(N'2026-11-21' AS Date), CAST(16688.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1550, 9, CAST(N'2026-11-20' AS Date), CAST(11000.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1551, 9, CAST(N'2026-11-19' AS Date), CAST(10875.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1552, 9, CAST(N'2026-11-18' AS Date), CAST(10750.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1553, 9, CAST(N'2026-11-17' AS Date), CAST(10625.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1554, 9, CAST(N'2026-11-16' AS Date), CAST(10500.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1555, 9, CAST(N'2026-11-15' AS Date), CAST(15563.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1556, 9, CAST(N'2026-11-14' AS Date), CAST(15375.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1557, 9, CAST(N'2026-11-13' AS Date), CAST(10125.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1558, 9, CAST(N'2026-11-12' AS Date), CAST(10000.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1559, 9, CAST(N'2026-11-11' AS Date), CAST(11875.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1560, 9, CAST(N'2026-11-10' AS Date), CAST(11750.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1561, 9, CAST(N'2026-11-09' AS Date), CAST(11625.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1562, 9, CAST(N'2026-11-08' AS Date), CAST(17250.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1563, 9, CAST(N'2026-11-07' AS Date), CAST(17063.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1564, 9, CAST(N'2026-11-06' AS Date), CAST(11250.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1565, 9, CAST(N'2026-11-05' AS Date), CAST(11125.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1566, 9, CAST(N'2026-11-04' AS Date), CAST(11000.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1567, 9, CAST(N'2026-11-03' AS Date), CAST(10875.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1568, 9, CAST(N'2026-11-02' AS Date), CAST(10750.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1569, 9, CAST(N'2026-11-01' AS Date), CAST(15938.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1570, 9, CAST(N'2026-10-31' AS Date), CAST(15750.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1571, 10, CAST(N'2026-11-29' AS Date), CAST(12454.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1572, 10, CAST(N'2026-11-28' AS Date), CAST(12300.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1573, 10, CAST(N'2026-11-27' AS Date), CAST(12198.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1574, 10, CAST(N'2026-11-26' AS Date), CAST(12095.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1575, 10, CAST(N'2026-11-25' AS Date), CAST(11993.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1576, 10, CAST(N'2026-11-24' AS Date), CAST(11890.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1577, 10, CAST(N'2026-11-23' AS Date), CAST(11788.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1578, 10, CAST(N'2026-11-22' AS Date), CAST(17528.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1579, 10, CAST(N'2026-11-21' AS Date), CAST(17374.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1580, 10, CAST(N'2026-11-20' AS Date), CAST(11480.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1581, 10, CAST(N'2026-11-19' AS Date), CAST(11378.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1582, 10, CAST(N'2026-11-18' AS Date), CAST(11275.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1583, 10, CAST(N'2026-11-17' AS Date), CAST(11173.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1584, 10, CAST(N'2026-11-16' AS Date), CAST(11070.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1585, 10, CAST(N'2026-11-15' AS Date), CAST(16451.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1586, 10, CAST(N'2026-11-14' AS Date), CAST(16298.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1587, 10, CAST(N'2026-11-13' AS Date), CAST(10763.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1588, 10, CAST(N'2026-11-12' AS Date), CAST(10660.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1589, 10, CAST(N'2026-11-11' AS Date), CAST(10558.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1590, 10, CAST(N'2026-11-10' AS Date), CAST(10455.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1591, 10, CAST(N'2026-11-09' AS Date), CAST(10353.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1592, 10, CAST(N'2026-11-08' AS Date), CAST(15375.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1593, 10, CAST(N'2026-11-07' AS Date), CAST(15221.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1594, 10, CAST(N'2026-11-06' AS Date), CAST(10045.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1595, 10, CAST(N'2026-11-05' AS Date), CAST(9943.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1596, 10, CAST(N'2026-11-04' AS Date), CAST(9840.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1597, 10, CAST(N'2026-11-03' AS Date), CAST(9738.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1598, 10, CAST(N'2026-11-02' AS Date), CAST(9635.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1599, 10, CAST(N'2026-11-01' AS Date), CAST(14299.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
INSERT [dbo].[Turnovers] ([TurnoverId], [StoreId], [Date], [Amount], [CreatedAt]) VALUES (1600, 10, CAST(N'2026-10-31' AS Date), CAST(14145.00 AS Decimal(18, 2)), CAST(N'2026-12-30T19:34:33.053' AS DateTime))
SET IDENTITY_INSERT [dbo].[Turnovers] OFF
SET IDENTITY_INSERT [dbo].[Users] ON 

INSERT [dbo].[Users] ([UserId], [RoleId], [FullName], [Username], [PasswordHash], [Email], [Phone], [IsActive], [CreatedAt], [StoreId]) VALUES (1, 1, N'Sistem Yöneticisi', N'admin', N'PBKDF2$100000$mEakP6C6VDscXYLrd1IDbw==$ZRzWDSflCs+/h39K+TSw3dsV49IxpI2dgIO6G+hH+To=', N'admin@avm.com', N'5551112233', 1, CAST(N'2026-01-09T11:36:53.927' AS DateTime), NULL)
INSERT [dbo].[Users] ([UserId], [RoleId], [FullName], [Username], [PasswordHash], [Email], [Phone], [IsActive], [CreatedAt], [StoreId]) VALUES (2, 3, N'Ahmet Yılmaz (Mavi)', N'mavi_mudur', N'PBKDF2$100000$/FlKQ1BXHGOZRkvfuu9LRA==$8yA+1VpbXo731TW6ctiolpzYIXEVwa3nvh0ACuhRKhM=', N'ahmet.y@mavi.com', N'5559990001', 1, CAST(N'2026-01-09T11:36:53.927' AS DateTime), 1)
INSERT [dbo].[Users] ([UserId], [RoleId], [FullName], [Username], [PasswordHash], [Email], [Phone], [IsActive], [CreatedAt], [StoreId]) VALUES (3, 3, N'Zeynep Kaya (LCW)', N'lcw_mudur', N'PBKDF2$100000$kTQkrD72UlMupLFbzWgzJQ==$xxCaO8TQwFttfXjeHLXqs3Xf6qnRsr9FvZzf6GOUL64=', N'zeynep.k@lcw.com', N'5559990002', 1, CAST(N'2026-01-09T11:36:53.927' AS DateTime), 2)
INSERT [dbo].[Users] ([UserId], [RoleId], [FullName], [Username], [PasswordHash], [Email], [Phone], [IsActive], [CreatedAt], [StoreId]) VALUES (4, 3, N'Mustafa Çelik (Zara)', N'zara_mudur', N'PBKDF2$100000$7VNId0ou3npNNU2Snh7TLQ==$0L4u0RZGUqEOYI6Olo6RK4+0e7yhjCQp31MXTrHf+Vg=', N'mustafa.c@zara.com', N'5559990003', 1, CAST(N'2026-01-09T11:36:53.927' AS DateTime), 3)
INSERT [dbo].[Users] ([UserId], [RoleId], [FullName], [Username], [PasswordHash], [Email], [Phone], [IsActive], [CreatedAt], [StoreId]) VALUES (5, 3, N'Ayşe Demir (Boyner)', N'boyner_mudur', N'PBKDF2$100000$j5ZtL01stHLKBQHe77T2+A==$M4hB+6VsfEGaY4WBlXQnYPmkacfw+N5n+wjng4YCeT0=', N'ayse.d@boyner.com', N'5559990004', 1, CAST(N'2026-01-09T11:36:53.927' AS DateTime), 4)
INSERT [dbo].[Users] ([UserId], [RoleId], [FullName], [Username], [PasswordHash], [Email], [Phone], [IsActive], [CreatedAt], [StoreId]) VALUES (6, 3, N'Mehmet Öz (Teknosa)', N'teknosa_mudur', N'PBKDF2$100000$PX1OGWq+xoSnEjLGzrCl+g==$arYo00dhDzjVzC7WmEFB5q5hmrpZvEtcjVEtAznJUFQ=', N'mehmet.o@teknosa.com', N'5559990005', 1, CAST(N'2026-01-09T11:36:53.927' AS DateTime), 5)
INSERT [dbo].[Users] ([UserId], [RoleId], [FullName], [Username], [PasswordHash], [Email], [Phone], [IsActive], [CreatedAt], [StoreId]) VALUES (7, 3, N'Fatma Şahin (Media)', N'media_mudur', N'PBKDF2$100000$QZnxnWQUpNndaZFynF4qFw==$ENopUELfGpOJQ98SSEFRuvMjVef3T0/UziQzZKKgRvY=', N'fatma.s@media.com', N'5559990006', 1, CAST(N'2026-01-09T11:36:53.927' AS DateTime), 6)
INSERT [dbo].[Users] ([UserId], [RoleId], [FullName], [Username], [PasswordHash], [Email], [Phone], [IsActive], [CreatedAt], [StoreId]) VALUES (8, 3, N'Canan Dağ (Starbucks)', N'starbucks_mudur', N'PBKDF2$100000$K0hqqwAEemZxoLW6O0g2yQ==$tVId7hUgfUt+FVuXaPVEyrL9cTJY3y4TnMrZJ28yW+A=', N'canan.d@sbux.com', N'5559990007', 1, CAST(N'2026-01-09T11:36:53.927' AS DateTime), 7)
INSERT [dbo].[Users] ([UserId], [RoleId], [FullName], [Username], [PasswordHash], [Email], [Phone], [IsActive], [CreatedAt], [StoreId]) VALUES (9, 3, N'Murat Boz (Mado)', N'mado_mudur', N'PBKDF2$100000$kv+F2hiHnQT2d51OeoLTkA==$dLPX7j8bL4Y5UhKhD7kWi7VqWAChKcnwVw8FnfG3byw=', N'murat.b@mado.com', N'5559990008', 1, CAST(N'2026-01-09T11:36:53.927' AS DateTime), 8)
INSERT [dbo].[Users] ([UserId], [RoleId], [FullName], [Username], [PasswordHash], [Email], [Phone], [IsActive], [CreatedAt], [StoreId]) VALUES (10, 3, N'Selin Yurt (BK)', N'burger_mudur', N'PBKDF2$100000$MaPbv5ahxcRvurXEEBvF7A==$Y5cKiKr/dg9wfZx2R8j3UttLmwiM37INRbyTVWDyJ2w=', N'selin.y@bk.com', N'5559990009', 1, CAST(N'2026-01-09T11:36:53.927' AS DateTime), 9)
INSERT [dbo].[Users] ([UserId], [RoleId], [FullName], [Username], [PasswordHash], [Email], [Phone], [IsActive], [CreatedAt], [StoreId]) VALUES (11, 3, N'Kemal Sunal (Eczane)', N'eczane_mudur', N'PBKDF2$100000$7J7MoBYluDsoCYUuXqhvXQ==$/N17KgTRT8g8fQ5I3pj0Sj6A05hq5MGpYmabijyhfaQ=', N'kemal.s@eczane.com', N'5559990010', 1, CAST(N'2026-01-09T11:36:53.927' AS DateTime), 10)
INSERT [dbo].[Users] ([UserId], [RoleId], [FullName], [Username], [PasswordHash], [Email], [Phone], [IsActive], [CreatedAt], [StoreId]) VALUES (12, 2, N'Hakan Çelik (Güvenlik)', N'guvenlik_sef', N'PBKDF2$100000$AZqWb3KJFMpsWto+//Ybhw==$xowlsBgxcpK+24+sd1cbe/Gd0oZ6YQALBMmPJ+L4oyM=', N'hakan.c@avm.com', N'5558887777', 1, CAST(N'2026-01-09T11:36:53.927' AS DateTime), NULL)
INSERT [dbo].[Users] ([UserId], [RoleId], [FullName], [Username], [PasswordHash], [Email], [Phone], [IsActive], [CreatedAt], [StoreId]) VALUES (13, 2, N'Elif Polat (Temizlik)', N'temizlik_sef', N'PBKDF2$100000$dXuP6atdg7vrrHI21UG3NQ==$oSX8VnbcEjHdrVze+pmxPtXJkQ43YpQ7dAQN6w+lrGM=', N'elif.p@avm.com', N'5558886666', 1, CAST(N'2026-01-09T11:36:53.927' AS DateTime), NULL)
SET IDENTITY_INSERT [dbo].[Users] OFF
SET ANSI_PADDING ON

GO
ALTER TABLE [dbo].[Users] ADD UNIQUE NONCLUSTERED 
(
	[Username] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON)
GO
ALTER TABLE [dbo].[Contracts] ADD  CONSTRAINT [DF_Contracts_TurnoverRate]  DEFAULT ((0)) FOR [TurnoverRate]
GO
ALTER TABLE [dbo].[Employees] ADD  DEFAULT ('Active') FOR [Status]
GO
ALTER TABLE [dbo].[Employees] ADD  DEFAULT (getdate()) FOR [StartDate]
GO
ALTER TABLE [dbo].[Employees] ADD  DEFAULT ((0)) FOR [WorkedDays]
GO
ALTER TABLE [dbo].[LeaveRequests] ADD  DEFAULT ('Pending') FOR [Status]
GO
ALTER TABLE [dbo].[LeaveRequests] ADD  DEFAULT (getdate()) FOR [CreatedAt]
GO
ALTER TABLE [dbo].[Messages] ADD  DEFAULT ((0)) FOR [IsRead]
GO
ALTER TABLE [dbo].[Payments] ADD  DEFAULT (getdate()) FOR [PaidAt]
GO
ALTER TABLE [dbo].[Rents] ADD  DEFAULT ((0)) FOR [IsPaid]
GO
ALTER TABLE [dbo].[Rents] ADD  DEFAULT ((0)) FOR [LateFee]
GO
ALTER TABLE [dbo].[ServiceRequests] ADD  DEFAULT ('Pending') FOR [Status]
GO
ALTER TABLE [dbo].[ServiceRequests] ADD  DEFAULT (getdate()) FOR [CreatedAt]
GO
ALTER TABLE [dbo].[StoreEmployees] ADD  DEFAULT ((1)) FOR [IsActive]
GO
ALTER TABLE [dbo].[Stores] ADD  CONSTRAINT [DF_Stores_IsActive]  DEFAULT ((1)) FOR [IsActive]
GO
ALTER TABLE [dbo].[Stores] ADD  CONSTRAINT [DF_Stores_CreatedAt]  DEFAULT (getdate()) FOR [CreatedAt]
GO
ALTER TABLE [dbo].[Stores] ADD  CONSTRAINT [DF_Stores_UpdatedAt]  DEFAULT (NULL) FOR [UpdatedAt]
GO
ALTER TABLE [dbo].[Tasks] ADD  DEFAULT ((0)) FOR [IsCompleted]
GO
ALTER TABLE [dbo].[Tasks] ADD  DEFAULT (getdate()) FOR [AssignedAt]
GO
ALTER TABLE [dbo].[Tenants] ADD  CONSTRAINT [DF_Tenants_Status]  DEFAULT ((1)) FOR [Status]
GO
ALTER TABLE [dbo].[Tickets] ADD  DEFAULT ('Open') FOR [Status]
GO
ALTER TABLE [dbo].[Tickets] ADD  DEFAULT (getdate()) FOR [CreatedAt]
GO
ALTER TABLE [dbo].[Turnovers] ADD  DEFAULT (getdate()) FOR [CreatedAt]
GO
ALTER TABLE [dbo].[Users] ADD  DEFAULT ((1)) FOR [IsActive]
GO
ALTER TABLE [dbo].[Users] ADD  DEFAULT (getdate()) FOR [CreatedAt]
GO
ALTER TABLE [dbo].[CommonExpenses]  WITH CHECK ADD FOREIGN KEY([TenantId])
REFERENCES [dbo].[Tenants] ([TenantId])
GO
ALTER TABLE [dbo].[Contracts]  WITH CHECK ADD FOREIGN KEY([TenantId])
REFERENCES [dbo].[Tenants] ([TenantId])
GO
ALTER TABLE [dbo].[Employees]  WITH CHECK ADD FOREIGN KEY([StoreId])
REFERENCES [dbo].[Stores] ([StoreId])
GO
ALTER TABLE [dbo].[Employees]  WITH CHECK ADD FOREIGN KEY([UserId])
REFERENCES [dbo].[Users] ([UserId])
GO
ALTER TABLE [dbo].[Expenses]  WITH CHECK ADD  CONSTRAINT [FK_Expenses_ExpenseCategories] FOREIGN KEY([ExpenseCategoryId])
REFERENCES [dbo].[ExpenseCategories] ([ExpenseCategoryId])
GO
ALTER TABLE [dbo].[Expenses] CHECK CONSTRAINT [FK_Expenses_ExpenseCategories]
GO
ALTER TABLE [dbo].[LeaveRequests]  WITH CHECK ADD FOREIGN KEY([EmployeeId])
REFERENCES [dbo].[Employees] ([EmployeeId])
GO
ALTER TABLE [dbo].[Payments]  WITH CHECK ADD FOREIGN KEY([RentId])
REFERENCES [dbo].[Rents] ([RentId])
GO
ALTER TABLE [dbo].[Payments]  WITH CHECK ADD FOREIGN KEY([TenantId])
REFERENCES [dbo].[Tenants] ([TenantId])
GO
ALTER TABLE [dbo].[Rents]  WITH CHECK ADD FOREIGN KEY([ContractId])
REFERENCES [dbo].[Contracts] ([ContractId])
GO
ALTER TABLE [dbo].[ServiceRequests]  WITH CHECK ADD FOREIGN KEY([StoreId])
REFERENCES [dbo].[Stores] ([StoreId])
GO
ALTER TABLE [dbo].[Shifts]  WITH CHECK ADD FOREIGN KEY([EmployeeId])
REFERENCES [dbo].[Employees] ([EmployeeId])
GO
ALTER TABLE [dbo].[StoreEmployees]  WITH CHECK ADD FOREIGN KEY([StoreId])
REFERENCES [dbo].[Stores] ([StoreId])
GO
ALTER TABLE [dbo].[Tasks]  WITH CHECK ADD FOREIGN KEY([EmployeeId])
REFERENCES [dbo].[Employees] ([EmployeeId])
GO
ALTER TABLE [dbo].[Tenants]  WITH CHECK ADD FOREIGN KEY([StoreId])
REFERENCES [dbo].[Stores] ([StoreId])
GO
ALTER TABLE [dbo].[Tenants]  WITH CHECK ADD FOREIGN KEY([UserId])
REFERENCES [dbo].[Users] ([UserId])
GO
ALTER TABLE [dbo].[Tickets]  WITH CHECK ADD FOREIGN KEY([TenantId])
REFERENCES [dbo].[Tenants] ([TenantId])
GO
ALTER TABLE [dbo].[Turnovers]  WITH CHECK ADD FOREIGN KEY([StoreId])
REFERENCES [dbo].[Stores] ([StoreId])
GO
ALTER TABLE [dbo].[Users]  WITH CHECK ADD FOREIGN KEY([RoleId])
REFERENCES [dbo].[Roles] ([RoleId])
GO
ALTER TABLE [dbo].[Users]  WITH CHECK ADD  CONSTRAINT [FK_Users_Stores_User] FOREIGN KEY([StoreId])
REFERENCES [dbo].[Stores] ([StoreId])
GO
ALTER TABLE [dbo].[Users] CHECK CONSTRAINT [FK_Users_Stores_User]
GO
SET NOEXEC OFF;
GO
