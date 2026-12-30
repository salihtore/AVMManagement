using System;
using System.Linq;
using AVM.Core.Entities;
using AVM.DataAccess;

namespace AVM.Business
{
    public class TenantManager
    {
        /// <summary>
        /// Kiracı listesi: mağaza ve yürürlükteki sözleşme bilgileriyle.
        /// </summary>
        public object GetTenantList()
        {
            using (var uow = new UnitOfWork())
            {
                var today = DateTime.Today;
                var stores = uow.Stores.GetAll().ToDictionary(s => s.StoreId, s => s.StoreName);
                var contracts = uow.Contracts.GetAll().Where(c => c.StartDate <= today && c.EndDate >= today).ToList();

                return (from t in uow.Tenants.GetAll().ToList()
                        let contract = t.Status ? contracts.FirstOrDefault(c => c.TenantId == t.TenantId) : null
                        orderby t.Status descending, t.CompanyName
                        select new
                        {
                            t.TenantId,
                            t.CompanyName,
                            StoreName = t.StoreId.HasValue && stores.ContainsKey(t.StoreId.Value) ? stores[t.StoreId.Value] : "-",
                            t.ContactName,
                            Phone = t.ContactPhone,
                            t.Email,
                            MonthlyRent = contract != null ? contract.MonthlyRent : (decimal?)null,
                            TurnoverRate = contract != null && contract.TurnoverRate > 0 ? "%" + contract.TurnoverRate.ToString("0.##") : "-",
                            ContractEnd = contract != null ? contract.EndDate : (DateTime?)null,
                            Status = t.Status ? "Active" : "Inactive"
                        }).ToList();
            }
        }

        public Tenant GetTenant(int tenantId)
        {
            using (var uow = new UnitOfWork()) return uow.Tenants.Get(tenantId);
        }

        /// <summary>
        /// Kiracıyı ekler veya (TenantId doluysa) günceller.
        /// </summary>
        public void SaveTenant(Tenant tenant)
        {
            if (string.IsNullOrWhiteSpace(tenant.CompanyName)) throw new Exception("Firma adı zorunludur.");
            if (tenant.StoreId == null) throw new Exception("Lütfen bir mağaza seçiniz.");
            if (!string.IsNullOrWhiteSpace(tenant.Email) && !tenant.Email.Contains("@")) throw new Exception("E-posta adresi geçersiz.");
            if (tenant.Status) EnsureStoreAvailable(tenant.StoreId.Value, tenant.TenantId);

            using (var uow = new UnitOfWork())
            {
                if (tenant.TenantId == 0) uow.Tenants.Add(tenant);
                else uow.Tenants.Update(tenant);
                uow.Save();
            }
        }

        /// <summary>
        /// Bir mağazada aynı anda tek aktif kiracı olabilir.
        /// </summary>
        public void EnsureStoreAvailable(int storeId, int? exceptTenantId = null)
        {
            using (var uow = new UnitOfWork())
            {
                var other = uow.Tenants.GetAll().FirstOrDefault(t =>
                    t.StoreId == storeId && t.Status && (exceptTenantId == null || t.TenantId != exceptTenantId));
                if (other != null)
                    throw new Exception("Bu mağazada zaten aktif bir kiracı var: " + other.CompanyName);
            }
        }

        public Contract AddContract(int tenantId, DateTime startDate, DateTime endDate,
            decimal monthlyRent, decimal depositAmount, int paymentDay, decimal turnoverRate = 0)
        {
            startDate = startDate.Date;
            endDate = endDate.Date;

            if (endDate <= startDate) throw new Exception("Bitiş tarihi başlangıç tarihinden sonra olmalıdır.");
            if (monthlyRent <= 0) throw new Exception("Aylık kira 0'dan büyük olmalıdır.");
            if (depositAmount < 0) throw new Exception("Depozito negatif olamaz.");
            if (paymentDay < 1 || paymentDay > 28) throw new Exception("Ödeme günü 1 ile 28 arasında olmalıdır.");

            if (turnoverRate < 0 || turnoverRate > 100) throw new Exception("Ciro payı 0 ile 100 arasında olmalıdır.");

            using (var uow = new UnitOfWork())
            {
                var tenant = uow.Tenants.Get(tenantId);
                if (tenant == null) throw new Exception("Kiracı bulunamadı.");
                if (!tenant.Status) throw new Exception("Pasif kiracıya sözleşme eklenemez.");

                if (uow.Contracts.GetAll().Any(c =>
                        c.TenantId == tenantId && c.StartDate <= endDate && c.EndDate >= startDate))
                    throw new Exception("Kiracının bu tarih aralığıyla çakışan bir sözleşmesi var.");

                var contract = new Contract
                {
                    TenantId = tenantId,
                    StartDate = startDate,
                    EndDate = endDate,
                    MonthlyRent = monthlyRent,
                    DepositAmount = depositAmount,
                    PaymentDay = paymentDay,
                    TurnoverRate = turnoverRate
                };
                uow.Contracts.Add(contract);
                uow.Save();
                return contract;
            }
        }

        /// <summary>
        /// Kiracıyı silmez: süren sözleşmelerini bugün itibarıyla bitirir ve kiracıyı pasife alır.
        /// Böylece kira ve ödeme geçmişi korunur.
        /// </summary>
        public void TerminateContract(int tenantId)
        {
            using (var uow = new UnitOfWork())
            {
                var tenant = uow.Tenants.Get(tenantId);
                if (tenant == null) throw new Exception("Kiracı bulunamadı.");
                if (!tenant.Status) throw new Exception("Bu kiracının sözleşmesi zaten feshedilmiş.");

                var today = DateTime.Today;
                foreach (var contract in uow.Contracts.GetAll()
                             .Where(c => c.TenantId == tenantId && c.EndDate > today).ToList())
                {
                    contract.EndDate = contract.StartDate > today ? contract.StartDate : today;
                }

                tenant.Status = false;
                uow.Save();
            }
        }
    }
}
