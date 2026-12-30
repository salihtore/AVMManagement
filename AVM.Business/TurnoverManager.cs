using System;
using System.Collections.Generic;
using System.Data.Entity;
using System.Linq;
using AVM.Core.Entities;
using AVM.DataAccess;

namespace AVM.Business
{
    public class TurnoverRow
    {
        public string StoreName { get; set; }
        public string Category { get; set; }
        public DateTime Date { get; set; }
        public decimal Amount { get; set; }
    }

    public class TurnoverManager
    {
        private readonly UnitOfWork _uow;

        public TurnoverManager()
        {
            _uow = new UnitOfWork();
        }

        public List<Turnover> GetTurnoversByStore(int storeId)
        {
            return _uow.Turnovers.GetAll()
                .Where(t => t.StoreId == storeId)
                .OrderByDescending(t => t.Date)
                .ToList();
        }

        /// <summary>
        /// Yönetici raporu: verilen tarihten bugüne tüm mağazaların ciroları.
        /// </summary>
        public List<TurnoverRow> GetTurnoverReport(DateTime since)
        {
            since = since.Date;
            return (from t in _uow.Turnovers.GetAll()
                    join s in _uow.Stores.GetAll() on t.StoreId equals s.StoreId
                    where t.Date >= since
                    orderby t.Date descending, s.StoreName
                    select new TurnoverRow { StoreName = s.StoreName, Category = s.Category, Date = t.Date, Amount = t.Amount })
                   .ToList();
        }

        public void AddTurnover(Turnover turnover)
        {
            if (turnover.Amount <= 0)
                throw new Exception("Ciro tutarı 0'dan büyük olmalıdır.");

            var date = turnover.Date.Date;
            if (date > DateTime.Today)
                throw new Exception("İleri tarihli ciro girilemez.");

            if (_uow.Turnovers.GetAll().Any(t => t.StoreId == turnover.StoreId && DbFunctions.TruncateTime(t.Date) == date))
                throw new Exception("Bu tarih için ciro zaten bildirilmiş.");

            turnover.Date = date;
            _uow.Turnovers.Add(turnover);
            _uow.Save();
        }
    }
}
