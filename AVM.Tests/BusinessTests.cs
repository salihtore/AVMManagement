using System;
using System.Linq;
using AVM.Business;
using AVM.Core.Entities;
using AVM.DataAccess;
using Microsoft.VisualStudio.TestTools.UnitTesting;

namespace AVM.Tests
{
    [TestClass]
    public class PasswordHasherTests
    {
        [TestMethod]
        public void DogruSifreDogrulanir_YanlisSifreReddedilir()
        {
            var hash = PasswordHasher.Hash("123456");
            Assert.IsTrue(PasswordHasher.Verify("123456", hash));
            Assert.IsFalse(PasswordHasher.Verify("1234567", hash));
        }

        [TestMethod]
        public void AyniSifreninOzetleriFarklidir()
        {
            Assert.AreNotEqual(PasswordHasher.Hash("123456"), PasswordHasher.Hash("123456"));
        }

        [TestMethod]
        [DataRow("123456")]
        [DataRow("")]
        [DataRow(null)]
        [DataRow("PBKDF2$x$y$z")]
        [DataRow("PBKDF2$1000$***$***")]
        public void GecersizOzetleGirisYapilamaz(string stored)
        {
            Assert.IsFalse(PasswordHasher.Verify("123456", stored));
        }
    }

    [TestClass]
    public class AuthManagerTests
    {
        private static string NewUser(bool active)
        {
            var name = "u" + Guid.NewGuid().ToString("N").Substring(0, 8);
            using (var uow = new UnitOfWork())
            {
                uow.Users.Add(new User { Username = name, FullName = name, PasswordHash = PasswordHasher.Hash("gizli"), RoleId = 1, IsActive = active, CreatedAt = DateTime.Now });
                uow.Save();
            }
            return name;
        }

        [TestMethod]
        public void AktifKullaniciGirebilir()
        {
            var name = NewUser(true);
            Assert.AreEqual(name, new AuthManager().Login(name, "gizli").Username);
            Assert.IsNull(new AuthManager().Login(name, "yanlis"));
        }

        [TestMethod]
        public void PasifKullaniciGiremez()
        {
            Assert.IsNull(new AuthManager().Login(NewUser(false), "gizli"));
        }
    }

    [TestClass]
    public class RentTests
    {
        // Vadesi gelmemiş dönem: gecikme bedeli hesaba karışmaz.
        private static readonly DateTime NextMonth = new DateTime(DateTime.Today.Year, DateTime.Today.Month, 1).AddMonths(1);

        private static Contract NewContract(out int storeId)
        {
            storeId = TestDatabase.NewStore().StoreId;
            var tenant = TestDatabase.NewTenant(storeId);
            return new TenantManager().AddContract(tenant.TenantId, DateTime.Today.AddYears(-1), DateTime.Today.AddYears(1), 1000, 0, 5);
        }

        [TestMethod]
        public void KiraOlusturma_AyniAyIcinTekrarEklemez()
        {
            int storeId;
            NewContract(out storeId);
            Assert.IsTrue(new RentManager().GenerateCurrentMonthRents() >= 1);
            Assert.AreEqual(0, new RentManager().GenerateCurrentMonthRents());
            Assert.AreEqual(1, new RentManager().GetRentsByStore(storeId).Count);
        }

        [TestMethod]
        public void KismiOdemeSonraTamOdeme_DurumuVeBorcuGunceller()
        {
            int storeId;
            var contract = NewContract(out storeId);
            var rent = TestDatabase.NewRent(contract.ContractId, NextMonth, 1000);
            var manager = new RentManager();

            manager.MakePayment(rent.RentId, 400, "Nakit", "");
            Assert.AreEqual("Kısmi Ödendi", manager.GetRentsByStore(storeId).Single().PaidStatus);
            Assert.AreEqual(600m, new RentManager().GetStoreDebt(storeId));

            manager.MakePayment(rent.RentId, 600, "Nakit", "");
            Assert.AreEqual(0m, new RentManager().GetStoreDebt(storeId));
            using (var uow = new UnitOfWork()) Assert.IsTrue(uow.Rents.Get(rent.RentId).IsPaid);
        }

        [TestMethod]
        public void KalanBorctanFazlaOdemeAlinmaz()
        {
            int storeId;
            var rent = TestDatabase.NewRent(NewContract(out storeId).ContractId, NextMonth, 1000);
            Assert.ThrowsException<Exception>(() => new RentManager().MakePayment(rent.RentId, 1001, "Nakit", ""));
            Assert.ThrowsException<Exception>(() => new RentManager().MakePayment(rent.RentId, 0, "Nakit", ""));
        }

        [TestMethod]
        public void GecikmeBedeli_VadeVeSonOdemedenItibarenAnaparayaIsler()
        {
            var due = new DateTime(2026, 1, 5);
            Assert.AreEqual(0m, RentManager.CalculateLateFee(1000, 0, due, null, due));
            Assert.AreEqual(15m, RentManager.CalculateLateFee(1000, 0, due, null, due.AddDays(10)));
            Assert.AreEqual(3m, RentManager.CalculateLateFee(1000, 600, due, due.AddDays(5), due.AddDays(10)));
            Assert.AreEqual(9m, RentManager.CalculateLateFee(1000, 400, due, due.AddDays(-2), due.AddDays(10)));
            Assert.AreEqual(0m, RentManager.CalculateLateFee(1000, 1000, due, due.AddDays(5), due.AddDays(10)));
        }

        [TestMethod]
        public void GecikenKira_BedeliyleOdenmedenKapanmaz()
        {
            int storeId;
            var id = NewContract(out storeId).ContractId;
            var month = NextMonth.AddMonths(-3);
            var rent = TestDatabase.NewRent(id, month, 1000);
            var fee = 1.5m * (DateTime.Today - month.AddDays(4)).Days;

            Assert.AreEqual(1000 + fee, new RentManager().GetStoreDebt(storeId));
            new RentManager().MakePayment(rent.RentId, 1000, "Nakit", "");
            var row = new RentManager().GetRentsByStore(storeId).Single();
            Assert.AreEqual("Kısmi Ödendi", row.PaidStatus);
            Assert.AreEqual(fee, row.RemainingAmount);

            new RentManager().MakePayment(rent.RentId, fee, "Nakit", "");
            Assert.AreEqual(0m, new RentManager().GetStoreDebt(storeId));
            using (var uow = new UnitOfWork()) Assert.AreEqual(fee, uow.Rents.Get(rent.RentId).LateFee);
        }

        [TestMethod]
        public void CiroBazliKira_BuyukOlanTutariAlir()
        {
            Assert.AreEqual(1000m, RentManager.CalculateRent(1000, 0, 500000));
            Assert.AreEqual(1000m, RentManager.CalculateRent(1000, 5, 10000));
            Assert.AreEqual(2500m, RentManager.CalculateRent(1000, 5, 50000));

            var storeId = TestDatabase.NewStore().StoreId;
            var tenant = TestDatabase.NewTenant(storeId);
            new TenantManager().AddContract(tenant.TenantId, DateTime.Today.AddYears(-1), DateTime.Today.AddYears(1), 1000, 0, 5, 10);
            new TurnoverManager().AddTurnover(new Turnover { StoreId = storeId, Date = NextMonth.AddMonths(-2).AddDays(3), Amount = 30000, CreatedAt = DateTime.Now });
            new RentManager().GenerateCurrentMonthRents();
            Assert.AreEqual(3000m, new RentManager().GetRentsByStore(storeId).Single().Amount);
        }

        [TestMethod]
        public void DonemlerTariheGoreSiralanir()
        {
            int storeId;
            var id = NewContract(out storeId).ContractId;
            foreach (var month in new[] { 4, 12, 2, 8 }) TestDatabase.NewRent(id, new DateTime(2025, month, 1), 1);
            CollectionAssert.AreEqual(new[] { 12, 8, 4, 2 }, new RentManager().GetRentsByStore(storeId).Select(r => r.Period.Month).ToArray());
        }

        [TestMethod]
        public void VadeAyinSonGununuAsmaz()
        {
            Assert.AreEqual(new DateTime(2026, 2, 28), RentManager.GetDueDate(new DateTime(2026, 2, 1), 31));
        }
    }

    [TestClass]
    public class TenantAndStoreTests
    {
        [TestMethod]
        public void Fesih_KiraciyiSilmezPasifeAlir()
        {
            var tenant = TestDatabase.NewTenant(TestDatabase.NewStore().StoreId);
            var contract = new TenantManager().AddContract(tenant.TenantId, DateTime.Today.AddMonths(-1), DateTime.Today.AddYears(1), 500, 0, 1);

            new TenantManager().TerminateContract(tenant.TenantId);

            using (var uow = new UnitOfWork())
            {
                Assert.IsFalse(uow.Tenants.Get(tenant.TenantId).Status);
                Assert.AreEqual(DateTime.Today, uow.Contracts.Get(contract.ContractId).EndDate);
            }
        }

        [TestMethod]
        public void CakisanSozlesmeEklenemez()
        {
            var tenant = TestDatabase.NewTenant(TestDatabase.NewStore().StoreId);
            var manager = new TenantManager();
            manager.AddContract(tenant.TenantId, new DateTime(2026, 1, 1), new DateTime(2026, 12, 31), 500, 0, 1);
            Assert.ThrowsException<Exception>(() => manager.AddContract(tenant.TenantId, new DateTime(2026, 6, 1), new DateTime(2027, 6, 1), 500, 0, 1));
        }

        [TestMethod]
        public void AktifKiracisiOlanMagazaSilinemez()
        {
            var store = TestDatabase.NewStore();
            var tenant = TestDatabase.NewTenant(store.StoreId);
            Assert.ThrowsException<Exception>(() => new StoreManager().DeleteStore(store.StoreId));

            new TenantManager().TerminateContract(tenant.TenantId);
            Assert.AreEqual(DeleteResult.Deactivated, new StoreManager().DeleteStore(store.StoreId));
        }

        [TestMethod]
        public void KaydiOlmayanMagazaTamamenSilinir()
        {
            Assert.AreEqual(DeleteResult.Deleted, new StoreManager().DeleteStore(TestDatabase.NewStore().StoreId));
        }
    }

    [TestClass]
    public class PersonnelTests
    {
        [TestMethod]
        public void AvmPersonelininIzinTalebiYoneticiyeDuser()
        {
            var employee = TestDatabase.NewEmployee();
            new LeaveRequestManager().AddRequest(new LeaveRequest { EmployeeId = employee.EmployeeId, LeaveType = "Mazeret", Status = "Pending", StartDate = DateTime.Today, EndDate = DateTime.Today });
            var request = new LeaveRequestManager().GetAVMPersonnelRequests().Single(r => r.EmployeeId == employee.EmployeeId);
            Assert.AreEqual("Test Personel", request.EmployeeName);
        }

        [TestMethod]
        public void GecmisiOlanPersonelPasifeAlinir()
        {
            var employee = TestDatabase.NewEmployee();
            new TaskManager().AddTask(employee.EmployeeId, "Görev", "");
            Assert.AreEqual(DeleteResult.Deactivated, new PersonnelManager().DeleteEmployee(employee.EmployeeId));
            Assert.AreEqual(DeleteResult.Deleted, new PersonnelManager().DeleteEmployee(TestDatabase.NewEmployee().EmployeeId));
        }

        [TestMethod]
        public void CakisanVardiyaEklenemez()
        {
            var id = TestDatabase.NewEmployee().EmployeeId;
            var start = DateTime.Today.AddDays(1).AddHours(9);
            new ShiftManager().AddShift(id, start, start.AddHours(8), "", "");
            Assert.ThrowsException<Exception>(() => new ShiftManager().AddShift(id, start.AddHours(4), start.AddHours(12), "", ""));
            new ShiftManager().AddShift(id, start.AddHours(8), start.AddHours(10), "", "");
            Assert.AreEqual(2, new ShiftManager().GetShiftsByEmployee(id).Count);
        }

        [TestMethod]
        public void IzinliPersoneleVardiyaYazilmaz_CakisanIzinReddedilir()
        {
            var id = TestDatabase.NewEmployee().EmployeeId;
            Func<LeaveRequest> leave = () => new LeaveRequest { EmployeeId = id, LeaveType = "Mazeret", Status = "Pending", StartDate = DateTime.Today.AddDays(2), EndDate = DateTime.Today.AddDays(4), CreatedAt = DateTime.Now };
            var request = leave();
            new LeaveRequestManager().AddRequest(request);
            Assert.ThrowsException<Exception>(() => new LeaveRequestManager().AddRequest(leave()));

            new LeaveRequestManager().UpdateStatus(request.LeaveId, "Approved");
            var start = DateTime.Today.AddDays(3).AddHours(9);
            Assert.ThrowsException<Exception>(() => new ShiftManager().AddShift(id, start, start.AddHours(8), "", ""));
        }
    }

    [TestClass]
    public class UserAndMessageTests
    {
        private static int NewUser(int roleId = 1, int? storeId = null, int? employeeId = null)
        {
            var name = "k" + Guid.NewGuid().ToString("N").Substring(0, 8);
            new UserManager().SaveUser(new User { Username = name, FullName = name, RoleId = roleId, StoreId = storeId, IsActive = true }, "gizli1", employeeId);
            using (var uow = new UnitOfWork()) return uow.Users.GetAll().Single(u => u.Username == name).UserId;
        }

        [TestMethod]
        public void PersonelHesabiCalisanKaydinaBaglanir_IkinciHesapReddedilir()
        {
            var employee = TestDatabase.NewEmployee();
            var userId = NewUser(UserManager.PersonnelRole, null, employee.EmployeeId);
            Assert.AreEqual(employee.EmployeeId, new PersonnelManager().GetEmployeeByUserId(userId).EmployeeId);
            Assert.ThrowsException<Exception>(() => NewUser(UserManager.PersonnelRole, null, employee.EmployeeId));
        }

        [TestMethod]
        public void KullaniciKurallari()
        {
            var user = new UserManager().GetUser(NewUser());
            Assert.ThrowsException<Exception>(() => new UserManager().SaveUser(new User { Username = user.Username, FullName = "x", RoleId = 1 }, "gizli1", null));
            Assert.ThrowsException<Exception>(() => new UserManager().SaveUser(new User { Username = "yeni", FullName = "x", RoleId = 1 }, "123", null));
            Assert.ThrowsException<Exception>(() => NewUser(UserManager.StoreRole));
        }

        [TestMethod]
        public void SifreDegistirme_EskiSifreyiDogrular()
        {
            var id = NewUser();
            var name = new UserManager().GetUser(id).Username;
            Assert.ThrowsException<Exception>(() => new UserManager().ChangePassword(id, "yanlis", "yeniSifre"));
            new UserManager().ChangePassword(id, "gizli1", "yeniSifre");
            Assert.IsNull(new AuthManager().Login(name, "gizli1"));
            Assert.IsNotNull(new AuthManager().Login(name, "yeniSifre"));
        }

        [TestMethod]
        public void MesajiYalnizcaAlicisiOkunduYapar()
        {
            int sender = NewUser(), receiver = NewUser();
            new CommunicationManager().SendMessage(sender, receiver, " Merhaba ");
            var message = new CommunicationManager().GetMessagesForUser(receiver).Single();
            Assert.AreEqual("Merhaba", message.Content);
            Assert.AreEqual(new UserManager().GetUser(sender).FullName, message.SenderName);

            new CommunicationManager().MarkAsRead(message.MessageId, sender);
            Assert.AreEqual(1, new CommunicationManager().GetUnreadCount(receiver));
            new CommunicationManager().MarkAsRead(message.MessageId, receiver);
            Assert.AreEqual(0, new CommunicationManager().GetUnreadCount(receiver));
            Assert.ThrowsException<Exception>(() => new CommunicationManager().SendMessage(sender, sender, "x"));
        }
    }

    [TestClass]
    public class DashboardAndListTests
    {
        [TestMethod]
        public void MagazaOzetiVeListelerHesaplanir()
        {
            var storeId = TestDatabase.NewStore().StoreId;
            TestDatabase.NewTenant(storeId);
            TestDatabase.NewEmployee(storeId);
            new TurnoverManager().AddTurnover(new Turnover { StoreId = storeId, Date = DateTime.Today, Amount = 250, CreatedAt = DateTime.Now });

            var summary = new DashboardManager().GetStoreSummary(storeId);
            Assert.AreEqual(250m, summary.MonthTurnover);
            Assert.AreEqual(1, summary.EmployeeCount);
            Assert.AreEqual("Dolu", new StoreManager().GetStoreList().Single(s => s.StoreId == storeId).State);

            var admin = new DashboardManager().GetAdminSummary();
            Assert.AreEqual(6, admin.Months.Count);
            Assert.IsTrue(admin.OccupiedStores >= 1 && admin.OccupiedStores <= admin.TotalStores);
            Assert.IsNotNull(new TenantManager().GetTenantList());
            Assert.IsNotNull(new UserManager().GetUserList());
            Assert.IsNotNull(new PersonnelManager().GetEmployeeList(storeId));
        }
    }

    [TestClass]
    public class TurnoverTests
    {
        [TestMethod]
        public void AyniGuneIkinciCiroVeIleriTarihReddedilir()
        {
            var storeId = TestDatabase.NewStore().StoreId;
            var manager = new TurnoverManager();
            manager.AddTurnover(new Turnover { StoreId = storeId, Date = DateTime.Today, Amount = 100 });
            Assert.ThrowsException<Exception>(() => manager.AddTurnover(new Turnover { StoreId = storeId, Date = DateTime.Today, Amount = 50 }));
            Assert.ThrowsException<Exception>(() => manager.AddTurnover(new Turnover { StoreId = storeId, Date = DateTime.Today.AddDays(1), Amount = 50 }));
            Assert.ThrowsException<Exception>(() => manager.AddTurnover(new Turnover { StoreId = storeId, Date = DateTime.Today.AddDays(-1), Amount = 0 }));
        }
    }
}
