using System;
using System.Collections.Generic;
using System.Linq;
using AVM.Business;
using DevExpress.Data;
using DevExpress.XtraGrid;
using DevExpress.XtraGrid.Views.Grid;

namespace AVM.UI
{
    /// <summary>
    /// Yönetici için son 30 günün mağaza ciroları: solda kayıtlar, sağda mağaza toplamları.
    /// </summary>
    public class UCAdminTurnovers : ModulePage
    {
        private const int Days = 30;

        private readonly GridControl grid;
        private readonly GridView view;
        private readonly CardPanel panelChart = new CardPanel("Mağazalara Göre Toplam Ciro");

        public UCAdminTurnovers()
        {
            var panelGrid = new CardPanel($"Son {Days} Günün Ciroları");
            grid = CreateGrid(panelGrid, out view);
            view.OptionsView.ShowFooter = true;
            Body.Controls.Add(CreateColumns(panelGrid, panelChart));
            AddExport(view, "Ciro Raporu");
            AddSearch(grid, "Mağaza veya kategori ara...");
        }

        protected override void LoadData()
        {
            var rows = new TurnoverManager().GetTurnoverReport(DateTime.Today.AddDays(-Days));
            GridHelper.Bind(grid, rows);
            var amount = view.Columns["Amount"];
            amount.SummaryItem.SummaryType = SummaryItemType.Sum;
            amount.SummaryItem.DisplayFormat = "{0:c0}";
            view.Columns["StoreName"].SummaryItem.SetSummary(SummaryItemType.Custom, "Toplam");

            var chart = Charts.Bars(panelChart, false);
            Charts.AddBars(chart, "Ciro", Theme.Primary, rows.GroupBy(r => r.StoreName)
                .Select(g => new KeyValuePair<string, decimal>(g.Key, g.Sum(r => r.Amount))).OrderBy(g => g.Value), true);
        }
    }
}
