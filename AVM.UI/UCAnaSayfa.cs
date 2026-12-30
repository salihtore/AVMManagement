using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Forms;
using AVM.Business;
using DevExpress.XtraGrid;
using DevExpress.XtraGrid.Views.Grid;

namespace AVM.UI
{
    /// <summary>Yönetici ana sayfası: aylık göstergeler, gelir-gider grafiği, doluluk ve bekleyen kiralar.</summary>
    public class UCAnaSayfa : ModulePage
    {
        private readonly KpiCard cardIncome, cardExpense, cardNet, cardRequests;
        private readonly CardPanel panelBalance = new CardPanel("Son 6 Ay Gelir ve Gider");
        private readonly CardPanel panelOccupancy = new CardPanel("Doluluk");
        private readonly GridControl gridRents;

        public UCAnaSayfa()
        {
            cardIncome = new KpiCard("Bu Ay Gelir", Icons.Money, Theme.Success, () => Shell?.Open("Kira Ödemeleri"));
            cardExpense = new KpiCard("Bu Ay Gider", Icons.Expense, Theme.Danger, () => Shell?.Open("Giderler"));
            cardNet = new KpiCard("Net Kazanç", Icons.Chart, Theme.Primary);
            cardRequests = new KpiCard("Bekleyen Talep", Icons.Repair, Theme.Warning, () => Shell?.Open("Gelen Talepler"));

            var charts = CreateColumns(panelBalance, panelOccupancy);
            charts.ColumnStyles[0].Width = 68;
            charts.ColumnStyles[1].Width = 32;

            var panelRents = new CardPanel("Bekleyen Kira Ödemeleri") { Dock = DockStyle.Fill };
            GridView view;
            gridRents = CreateGrid(panelRents, out view);

            var rows = new TableLayoutPanel { Dock = DockStyle.Fill, ColumnCount = 1, RowCount = 2, BackColor = Theme.Background };
            rows.RowStyles.Add(new RowStyle(SizeType.Percent, 54));
            rows.RowStyles.Add(new RowStyle(SizeType.Percent, 46));
            charts.Margin = panelRents.Margin = Padding.Empty;
            rows.Controls.Add(charts, 0, 0);
            rows.Controls.Add(panelRents, 0, 1);

            Body.Controls.Add(rows);
            Body.Controls.Add(CreateCardRow(cardIncome, cardExpense, cardNet, cardRequests));
        }

        protected override void LoadData()
        {
            var summary = new DashboardManager().GetAdminSummary();
            var month = summary.Months.Last();
            var previous = summary.Months[summary.Months.Count - 2];
            decimal net = month.Income - month.Expense;

            cardIncome.SetValue(month.Income.ToString("C0"), "Geçen ay " + previous.Income.ToString("C0"));
            cardExpense.SetValue(month.Expense.ToString("C0"), "Geçen ay " + previous.Expense.ToString("C0"));
            cardNet.SetValue(net.ToString("C0"), "Geçen ay " + (previous.Income - previous.Expense).ToString("C0"), net >= 0 ? Theme.Primary : Theme.Danger);
            cardRequests.SetValue(summary.PendingRequests.ToString(), summary.PendingLeaves + " izin talebi de onay bekliyor");

            Func<Func<MonthlyBalance, decimal>, IEnumerable<KeyValuePair<string, decimal>>> values =
                pick => summary.Months.Select(m => new KeyValuePair<string, decimal>(m.Month.ToString("MMM yyyy"), pick(m)));
            var chart = Charts.Bars(panelBalance, true);
            Charts.AddBars(chart, "Gelir", Theme.Primary, values(m => m.Income));
            Charts.AddBars(chart, "Gider", System.Drawing.Color.FromArgb(251, 146, 60), values(m => m.Expense));

            int rate = summary.TotalStores == 0 ? 0 : (int)Math.Round(100.0 * summary.OccupiedStores / summary.TotalStores);
            Charts.Doughnut(panelOccupancy, "%" + rate,
                new KeyValuePair<string, int>("Dolu", summary.OccupiedStores),
                new KeyValuePair<string, int>("Boş", summary.TotalStores - summary.OccupiedStores));

            GridHelper.Bind(gridRents, new RentManager().GetUnpaidRents().Select(r => new
            {
                r.StoreName,
                r.TenantName,
                r.Period,
                r.DueDate,
                r.LateFee,
                r.RemainingAmount,
                Status = r.DueDate < DateTime.Today ? "Gecikmiş" : "Bekleniyor"
            }).ToList());
        }
    }
}
