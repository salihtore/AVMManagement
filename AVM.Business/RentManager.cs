using System;
using System.Collections.Generic;
using System.Linq;
using AVM.Core.Entities;
using AVM.DataAccess;

namespace AVM.Business
{
    public class RentManager
    {
        /// <summary>
        /// Vadesi geçen anaparaya uygulanan günlük gecikme oranı (%0,15).
        /// </summary>
        public const decimal DailyLateFeeRate = 0.0015m;

        private readonly UnitOfWork _uow;

        public RentManager()
        {
            _uow = new UnitOfWork();
        }

        /// <summary>
        /// Süren sözleşmeler için bu ayın kira kayıtlarını oluşturur; var olanları tekrar eklemez.
        /// Ciro payı olan sözleşmelerde önceki ayın cirosu da hesaba katılır.
        /// </summary>
        /// <returns>Yeni oluşturulan kira sayısı.</returns>
        public int GenerateCurrentMonthRents()
        {
            var today = DateTime.Today;
            var currentMonth = new DateTime(today.Year, today.Month, 1);

            var activeContracts = (from c in _uow.Contracts.GetAll()
                                   join t in _uow.Tenants.GetAll() on c.TenantId equals t.TenantId
                                   where t.Status && c.EndDate >= today && c.StartDate <= today
                                   select c).ToList();

            var existing = new HashSet<int>(_uow.Rents.GetAll()
                .Where(r => r.RentMonth == currentMonth)
                .Select(r => r.ContractId));

            var previousMonth = currentMonth.AddMonths(-1);
            var turnovers = (from u in _uow.Turnovers.GetAll()
                             join t in _uow.Tenants.GetAll() on u.StoreId equals t.StoreId
                             where t.Status && u.Date >= previousMonth && u.Date < currentMonth
                             group u by t.TenantId into g
                             select new { TenantId = g.Key, Total = g.Sum(x => x.Amount) })
                            .ToDictionary(x => x.TenantId, x => x.Total);

            int created = 0;
            foreach (var contract in activeContracts.Where(c => !existing.Contains(c.ContractId)))
            {
                decimal turnover;
                turnovers.TryGetValue(contract.TenantId, out turnover);

                _uow.Rents.Add(new Rent
                {
                    ContractId = contract.ContractId,
                    RentMonth = currentMonth,
                    Amount = CalculateRent(contract.MonthlyRent, contract.TurnoverRate, turnover),
                    IsPaid = false,
                    LateFee = 0,
                    PaidAt = null
                });
                created++;
            }

            _uow.Save();
            return created;
        }

        /// <summary>
        /// Ödemeyi ve kiranın güncel durumunu tek işlemde (transaction) kaydeder.
        /// </summary>
        public void MakePayment(int rentId, decimal amount, string paymentType, string description)
        {
            if (amount <= 0) throw new Exception("Tutar 0'dan büyük olmalıdır.");

            var rent = _uow.Rents.Get(rentId);
            if (rent == null) throw new Exception("Kira kaydı bulunamadı.");

            var contract = _uow.Contracts.Get(rent.ContractId);
            if (contract == null) throw new Exception("Sözleşme bulunamadı.");

            var payments = _uow.Payments.GetAll().Where(p => p.RentId == rentId);
            var alreadyPaid = payments.Sum(p => (decimal?)p.Amount) ?? 0;
            var lastPayment = payments.Max(p => (DateTime?)p.PaidAt);

            // Bugüne kadar işleyen gecikme bedeli ödeme anında kesinleşir.
            var lateFee = rent.IsPaid ? rent.LateFee : rent.LateFee + CalculateLateFee(rent.Amount, alreadyPaid,
                GetDueDate(rent.RentMonth, contract.PaymentDay), lastPayment, DateTime.Today);

            var remaining = rent.Amount + lateFee - alreadyPaid;
            if (amount > remaining)
                throw new Exception($"Tutar, kalan borçtan ({Math.Max(0, remaining):C2}) fazla olamaz.");

            rent.LateFee = lateFee;

            _uow.Payments.Add(new Payment
            {
                RentId = rentId,
                TenantId = contract.TenantId,
                Amount = amount,
                PaymentType = paymentType,
                Description = description,
                PaidAt = DateTime.Now
            });

            rent.IsPaid = amount == remaining;
            rent.PaidAt = rent.IsPaid ? DateTime.Now : (DateTime?)null;

            _uow.Save();
        }

        public List<RentRow> GetRentsByStore(int storeId)
        {
            return QueryRents(storeId, false);
        }

        public List<RentRow> GetAllRentsDetailed()
        {
            return QueryRents(null, false);
        }

        /// <summary>
        /// Aktif kiracıların ödenmemiş kiraları, vadesi en eski olandan başlayarak.
        /// </summary>
        public List<RentRow> GetUnpaidRents()
        {
            return QueryRents(null, true)
                .Where(r => r.RemainingAmount > 0)
                .OrderBy(r => r.DueDate).ThenBy(r => r.StoreName)
                .ToList();
        }

        /// <summary>
        /// Mağazanın aktif kiracısının gecikme bedeli dahil toplam kira borcu.
        /// </summary>
        public decimal GetStoreDebt(int storeId)
        {
            return QueryRents(storeId, true).Sum(r => r.RemainingAmount);
        }

        private List<RentRow> QueryRents(int? storeId, bool onlyActiveTenants)
        {
            var payments = _uow.Payments.GetAll();

            var query = from r in _uow.Rents.GetAll()
                        join c in _uow.Contracts.GetAll() on r.ContractId equals c.ContractId
                        join t in _uow.Tenants.GetAll() on c.TenantId equals t.TenantId
                        join s in _uow.Stores.GetAll() on t.StoreId equals s.StoreId
                        where (storeId == null || s.StoreId == storeId) && (!onlyActiveTenants || t.Status)
                        orderby r.RentMonth descending, s.StoreName
                        select new
                        {
                            r.RentId,
                            r.RentMonth,
                            s.StoreName,
                            t.CompanyName,
                            c.PaymentDay,
                            r.Amount,
                            r.LateFee,
                            r.IsPaid,
                            LastPayment = payments.Where(p => p.RentId == r.RentId).Max(p => (DateTime?)p.PaidAt),
                            Paid = payments.Where(p => p.RentId == r.RentId).Sum(p => (decimal?)p.Amount) ?? 0,
                            r.PaidAt
                        };

            return query.ToList().Select(x =>
            {
                var dueDate = GetDueDate(x.RentMonth, x.PaymentDay);
                var lateFee = x.IsPaid ? x.LateFee
                    : x.LateFee + CalculateLateFee(x.Amount, x.Paid, dueDate, x.LastPayment, DateTime.Today);
                return new RentRow
                {
                    RentId = x.RentId,
                    Period = x.RentMonth,
                    StoreName = x.StoreName,
                    TenantName = x.CompanyName,
                    DueDate = dueDate,
                    Amount = x.Amount,
                    LateFee = lateFee,
                    PaidAmount = x.Paid,
                    RemainingAmount = Math.Max(0, x.Amount + lateFee - x.Paid),
                    PaidStatus = GetPaidStatus(x.Amount + lateFee, x.Paid),
                    PaidDate = x.PaidAt
                };
            }).ToList();
        }

        /// <summary>
        /// Son ödemeden (ödeme yoksa vadeden) bugüne, ödenmemiş anapara üzerinden basit gecikme bedeli.
        /// Ödemeler önce anaparaya sayılır; gecikme bedeline ayrıca bedel işlemez.
        /// </summary>
        public static decimal CalculateLateFee(decimal amount, decimal paid, DateTime dueDate, DateTime? lastPayment, DateTime today)
        {
            var principal = amount - paid;
            if (principal <= 0) return 0;

            var from = lastPayment.HasValue && lastPayment.Value.Date > dueDate ? lastPayment.Value.Date : dueDate;
            int days = (today.Date - from).Days;
            return days <= 0 ? 0 : Math.Round(principal * DailyLateFeeRate * days, 2, MidpointRounding.AwayFromZero);
        }

        /// <summary>
        /// Ciro bazlı kira: sabit kira ile önceki ay cirosunun payından büyük olanı alınır.
        /// </summary>
        public static decimal CalculateRent(decimal monthlyRent, decimal turnoverRate, decimal previousMonthTurnover)
        {
            return Math.Max(monthlyRent, Math.Round(previousMonthTurnover * turnoverRate / 100, 2, MidpointRounding.AwayFromZero));
        }

        public static string GetPaidStatus(decimal amount, decimal paid)
        {
            if (paid >= amount) return "Tamamlandı";
            return paid > 0 ? "Kısmi Ödendi" : "Ödenmedi";
        }

        public static DateTime GetDueDate(DateTime rentMonth, int paymentDay)
        {
            int lastDay = DateTime.DaysInMonth(rentMonth.Year, rentMonth.Month);
            return new DateTime(rentMonth.Year, rentMonth.Month, Math.Min(Math.Max(paymentDay, 1), lastDay));
        }
    }
}
