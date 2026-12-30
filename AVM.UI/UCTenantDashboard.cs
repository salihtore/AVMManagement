using System.Collections.Generic;
using System.Linq;
using System.Windows.Forms;
using AVM.Business;
using DevExpress.XtraGrid;
using DevExpress.XtraGrid.Views.Grid;

namespace AVM.UI
{
    /// <summary>Mağaza ana sayfası: borç, ciro, personel ve duyurular.</summary>
    public class UCTenantDashboard : ModulePage
    {
        private readonly int _storeId;
        private readonly KpiCard cardDebt, cardTurnover, cardStaff, cardRequests;
        private readonly CardPanel panelChart = new CardPanel("Son 14 Günün Cirosu");
        private readonly GridControl gridAnnouncements;

        public UCTenantDashboard(int storeId)
        {
            _storeId = storeId;
            cardDebt = new KpiCard("Toplam Borç", Icons.Money, Theme.Success, () => Shell?.Open("Kira Geçmişi"));
            cardTurnover = new KpiCard("Bu Ay Ciro", Icons.Chart, Theme.Primary, () => Shell?.Open("Ciro Bildirimleri"));
            cardStaff = new KpiCard("Aktif Personel", Icons.Contact, Theme.Purple, () => Shell?.Open("Personel Listesi"));
            cardRequests = new KpiCard("Açık Destek Talebi", Icons.Repair, Theme.Warning, () => Shell?.Open("Destek Talepleri"));

            var panelAnnouncements = new CardPanel("Duyurular");
            GridView view;
            gridAnnouncements = CreateGrid(panelAnnouncements, out view);

            Body.Controls.Add(CreateColumns(panelChart, panelAnnouncements));
            Body.Controls.Add(CreateCardRow(cardDebt, cardTurnover, cardStaff, cardRequests));
        }

        protected override void LoadData()
        {
            var summary = new DashboardManager().GetStoreSummary(_storeId);
            var unpaid = new RentManager().GetRentsByStore(_storeId).Where(r => r.RemainingAmount > 0).ToList();
            decimal debt = new RentManager().GetStoreDebt(_storeId);

            cardDebt.SetValue(debt.ToString("C0"), debt > 0 ? $"{unpaid.Count} dönem, {unpaid.Sum(r => r.LateFee):C0} gecikme bedeli" : "Ödenmemiş kiranız yok",
                debt > 0 ? Theme.Danger : Theme.Success);
            cardTurnover.SetValue(summary.MonthTurnover.ToString("C0"), "Bildirilen günlük cirolar");
            cardStaff.SetValue(summary.EmployeeCount.ToString(), summary.PendingLeaves + " izin talebi bekliyor");
            cardRequests.SetValue(summary.PendingRequests.ToString(), "Yönetimin çözümünü bekliyor");

            var chart = Charts.Bars(panelChart, false);
            Charts.AddBars(chart, "Ciro", Theme.Primary, summary.LastTurnovers.Select(t => new KeyValuePair<string, decimal>(t.Date.ToString("d MMM"), t.Amount)));

            GridHelper.Bind(gridAnnouncements, new CommunicationManager().GetActiveAnnouncements(), "IsActive");
        }
    }
}
