using System;
using AVM.Core.Entities;
using AVM.DataAccess;
using AVM.DataAccess.Context;
using Microsoft.VisualStudio.TestTools.UnitTesting;

[assembly: DoNotParallelize]

namespace AVM.Tests
{
    [TestClass]
    public static class TestDatabase
    {
        [AssemblyInitialize]
        public static void Create(TestContext _)
        {
            using (var db = new AVMContext())
            {
                Guard(db);
                db.Database.Delete();
                db.Database.Create();
            }
        }

        [AssemblyCleanup]
        public static void Drop()
        {
            using (var db = new AVMContext())
            {
                Guard(db);
                db.Database.Delete();
            }
        }

        private static void Guard(AVMContext db)
        {
            if (db.Database.Connection.Database != "AVMDB_Test")
                throw new InvalidOperationException("Testler yalnızca AVMDB_Test üzerinde çalışabilir.");
        }

        // --- Test verisi üreticileri: her test kendi kayıtlarını oluşturur ---

        public static Store NewStore()
        {
            using (var uow = new UnitOfWork())
            {
                var store = new Store { StoreName = "Mağaza " + Guid.NewGuid().ToString("N").Substring(0, 6), SquareMeter = 100, Category = "Test" };
                uow.Stores.Add(store);
                uow.Save();
                return store;
            }
        }

        public static Tenant NewTenant(int storeId)
        {
            using (var uow = new UnitOfWork())
            {
                var tenant = new Tenant { StoreId = storeId, CompanyName = "Test A.Ş.", Status = true };
                uow.Tenants.Add(tenant);
                uow.Save();
                return tenant;
            }
        }

        public static Rent NewRent(int contractId, DateTime month, decimal amount)
        {
            using (var uow = new UnitOfWork())
            {
                var rent = new Rent { ContractId = contractId, RentMonth = month, Amount = amount };
                uow.Rents.Add(rent);
                uow.Save();
                return rent;
            }
        }

        public static Employee NewEmployee(int? storeId = null)
        {
            using (var uow = new UnitOfWork())
            {
                var employee = new Employee { FullName = "Test Personel", Position = "Güvenlik", Status = "Active", StoreId = storeId, StartDate = DateTime.Today };
                uow.Employees.Add(employee);
                uow.Save();
                return employee;
            }
        }
    }
}
