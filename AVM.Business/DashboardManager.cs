using System;
using System.Collections.Generic;
using System.Linq;
using AVM.Core.Entities;
using AVM.DataAccess;

namespace AVM.Business
{
    public class MonthlyBalance
    {
        public DateTime Month { get; set; }
        public decimal Income { get; set; }
        public decimal Expense { get; set; }
    }

    public class AdminSummary
    {
        public List<MonthlyBalance> Months { get; set; }
        public int TotalStores { get; set; }
        public int OccupiedStores { get; set; }
        public int PendingRequests { get; set; }
        public int PendingLeaves { get; set; }
    }

    public class StoreSummary
    {
        public decimal MonthTurnover { get; set; }
        public int EmployeeCount { get; set; }
        public int PendingRequests { get; set; }
        public int PendingLeaves { get; set; }
        public List<Turnover> LastTurnovers { get; set; }
    }

    public class EmployeeSummary
    {
        public Shift NextShift { get; set; }
        public int OpenTasks { get; set; }
        public int PendingLeaves { get; set; }
    }

    /// <summary>
    /// Ana sayfalarda gösterilen özet bilgiler.
    /// </summary>
    public class DashboardManager
    {
        public AdminSummary GetAdminSummary(int monthCount = 6)
        {
            var thisMonth = new DateTime(DateTime.Today.Year, DateTime.Today.Month, 1);
            var firstMonth = thisMonth.AddMonths(1 - monthCount);

            using (var uow = new UnitOfWork())
            {
                var income = uow.Payments.GetAll().Where(p => p.PaidAt >= firstMonth)
                    .GroupBy(p => new { p.PaidAt.Year, p.PaidAt.Month })
                    .Select(g => new { g.Key.Year, g.Key.Month, Total = g.Sum(p => p.Amount) }).ToList();
                var expense = uow.Expenses.GetAll().Where(e => e.ExpenseDate >= firstMonth)
                    .GroupBy(e => new { e.ExpenseDate.Year, e.ExpenseDate.Month })
                    .Select(g => new { g.Key.Year, g.Key.Month, Total = g.Sum(e => e.Amount) }).ToList();

                var tenants = uow.Tenants.GetAll().Where(t => t.Status);

                return new AdminSummary
                {
                    Months = Enumerable.Range(0, monthCount).Select(i => firstMonth.AddMonths(i)).Select(m => new MonthlyBalance
                    {
                        Month = m,
                        Income = income.Where(x => x.Year == m.Year && x.Month == m.Month).Sum(x => x.Total),
                        Expense = expense.Where(x => x.Year == m.Year && x.Month == m.Month).Sum(x => x.Total)
                    }).ToList(),
                    TotalStores = uow.Stores.GetAll().Count(s => s.IsActive),
                    OccupiedStores = uow.Stores.GetAll().Count(s => s.IsActive && tenants.Any(t => t.StoreId == s.StoreId)),
                    PendingRequests = uow.ServiceRequests.GetAll().Count(r => r.Status == "Pending"),
                    PendingLeaves = uow.LeaveRequests.GetAll().Count(l => l.Status == "Pending" && l.Employee.StoreId == null)
                };
            }
        }

        public StoreSummary GetStoreSummary(int storeId, int turnoverDays = 14)
        {
            var today = DateTime.Today;
            var thisMonth = new DateTime(today.Year, today.Month, 1);
            var since = today.AddDays(-turnoverDays);

            using (var uow = new UnitOfWork())
            {
                return new StoreSummary
                {
                    MonthTurnover = uow.Turnovers.GetAll().Where(t => t.StoreId == storeId && t.Date >= thisMonth).Sum(t => (decimal?)t.Amount) ?? 0,
                    EmployeeCount = uow.Employees.GetAll().Count(e => e.StoreId == storeId && e.Status == "Active"),
                    PendingRequests = uow.ServiceRequests.GetAll().Count(r => r.StoreId == storeId && r.Status == "Pending"),
                    PendingLeaves = uow.LeaveRequests.GetAll().Count(l => l.Status == "Pending" && l.Employee.StoreId == storeId),
                    LastTurnovers = uow.Turnovers.GetAll().Where(t => t.StoreId == storeId && t.Date >= since).OrderBy(t => t.Date).ToList()
                };
            }
        }

        public EmployeeSummary GetEmployeeSummary(int employeeId)
        {
            var now = DateTime.Now;
            using (var uow = new UnitOfWork())
            {
                return new EmployeeSummary
                {
                    NextShift = uow.Shifts.GetAll().Where(s => s.EmployeeId == employeeId && s.EndTime > now).OrderBy(s => s.StartTime).FirstOrDefault(),
                    OpenTasks = uow.Tasks.GetAll().Count(t => t.EmployeeId == employeeId && !t.IsCompleted),
                    PendingLeaves = uow.LeaveRequests.GetAll().Count(l => l.EmployeeId == employeeId && l.Status == "Pending")
                };
            }
        }
    }
}
