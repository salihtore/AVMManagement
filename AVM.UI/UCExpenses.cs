using AVM.Business;
using DevExpress.XtraGrid;
using DevExpress.XtraGrid.Views.Grid;

namespace AVM.UI
{
    /// <summary>AVM ortak giderleri.</summary>
    public class UCExpenses : ModulePage
    {
        private readonly GridControl grid;
        private readonly GridView view;
        private readonly ExpenseManager _manager = new ExpenseManager();

        public UCExpenses()
        {
            grid = CreateGrid(out view);
            AddAction("Gider Ekle", Icons.Add, () => Edit(() => new ExpenseForm()), true);
            AddAction("Sil", Icons.Delete, Delete, iconColor: Theme.Danger);
            AddExport(view, "Giderler");
            AddSearch(grid, "Giderlerde ara...");
        }

        protected override void LoadData()
        {
            GridHelper.Bind(grid, _manager.GetAllExpensesDetailed());
        }

        private void Delete()
        {
            int id;
            if (GridHelper.TryGetSelected(view, "ExpenseId", out id) && Msg.Confirm("Seçili gider kaydı silinsin mi?"))
                Run(() => _manager.DeleteExpense(id));
        }
    }
}
