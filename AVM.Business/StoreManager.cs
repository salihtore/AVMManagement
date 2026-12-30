using System;
using System.Collections.Generic;
using System.Linq;
using AVM.Core.Entities;
using AVM.DataAccess;

namespace AVM.Business
{
    /// <summary>
    /// Mağaza kartlarında gösterilen satır.
    /// </summary>
    public class StoreRow
    {
        public int StoreId { get; set; }
        public string StoreName { get; set; }
        public string StoreCode { get; set; }
        public string Category { get; set; }
        public string Place { get; set; }
        public string TenantName { get; set; }
        public string State { get; set; }
    }

    public class StoreManager
    {
        public List<StoreRow> GetStoreList()
        {
            using (var uow = new UnitOfWork())
            {
                var tenants = uow.Tenants.GetAll().Where(t => t.Status && t.StoreId != null).ToList();
                return (from s in uow.Stores.GetAll().ToList()
                        let tenant = tenants.FirstOrDefault(t => t.StoreId == s.StoreId)
                        orderby s.StoreName
                        select new StoreRow
                        {
                            StoreId = s.StoreId,
                            StoreName = s.StoreName,
                            StoreCode = s.StoreCode,
                            Category = s.Category,
                            Place = (s.FloorNumber == 0 ? "Zemin kat" : s.FloorNumber + ". kat") + "  ·  " + s.SquareMeter.ToString("0.#") + " m²",
                            TenantName = tenant != null ? tenant.CompanyName : "Kiracı yok",
                            State = !s.IsActive ? "Pasif" : tenant != null ? "Dolu" : "Boş"
                        }).ToList();
            }
        }

        public Store GetStore(int storeId)
        {
            using (var uow = new UnitOfWork()) return uow.Stores.Get(storeId);
        }

        /// <summary>
        /// Mağazayı ekler veya (StoreId doluysa) günceller.
        /// </summary>
        public void SaveStore(Store store)
        {
            if (string.IsNullOrWhiteSpace(store.StoreName)) throw new Exception("Mağaza adı boş olamaz.");
            if (store.SquareMeter <= 0) throw new Exception("Metrekare 0'dan büyük olmalıdır.");

            using (var uow = new UnitOfWork())
            {
                if (!string.IsNullOrWhiteSpace(store.StoreCode) &&
                    uow.Stores.GetAll().Any(s => s.StoreCode == store.StoreCode && s.StoreId != store.StoreId))
                    throw new Exception("Bu mağaza kodu başka bir mağazada kullanılıyor.");
                if (!store.IsActive && uow.Tenants.GetAll().Any(t => t.StoreId == store.StoreId && t.Status))
                    throw new Exception("Aktif kiracısı olan mağaza pasife alınamaz.");

                if (store.StoreId == 0) uow.Stores.Add(store);
                else
                {
                    store.UpdatedAt = DateTime.Now;
                    uow.Stores.Update(store);
                }
                uow.Save();
            }
        }

        /// <summary>
        /// Aktif kiracısı olan mağaza silinemez. Geçmiş kaydı olan mağaza pasife alınır,
        /// hiç kaydı olmayan mağaza tamamen silinir.
        /// </summary>
        public DeleteResult DeleteStore(int storeId)
        {
            using (var uow = new UnitOfWork())
            {
                var store = uow.Stores.Get(storeId);
                if (store == null) throw new Exception("Mağaza bulunamadı.");

                if (uow.Tenants.GetAll().Any(t => t.StoreId == storeId && t.Status))
                    throw new Exception("Bu mağazanın aktif bir kiracısı var. Önce kiracının sözleşmesini feshedin.");

                bool hasHistory =
                    uow.Tenants.GetAll().Any(t => t.StoreId == storeId) ||
                    uow.Employees.GetAll().Any(e => e.StoreId == storeId) ||
                    uow.Users.GetAll().Any(u => u.StoreId == storeId) ||
                    uow.Turnovers.GetAll().Any(t => t.StoreId == storeId) ||
                    uow.ServiceRequests.GetAll().Any(r => r.StoreId == storeId) ||
                    uow.StoreEmployees.GetAll().Any(e => e.StoreId == storeId);

                if (hasHistory)
                {
                    store.IsActive = false;
                    store.UpdatedAt = DateTime.Now;
                    uow.Save();
                    return DeleteResult.Deactivated;
                }

                uow.Stores.Delete(storeId);
                uow.Save();
                return DeleteResult.Deleted;
            }
        }
    }
}
