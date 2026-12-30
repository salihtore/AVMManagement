using AVM.Business;
using DevExpress.XtraGrid;
using DevExpress.XtraGrid.Views.Grid;

namespace AVM.UI
{
    /// <summary>Mağazanın günlük ciro bildirimleri.</summary>
    public class UCTurnover : ModulePage
    {
        private readonly int _storeId;
        private readonly GridControl grid;

        public UCTurnover(int storeId)
        {
            _storeId = storeId;
            GridView view;
            grid = CreateGrid(out view);
            AddAction("Ciro Bildir", Icons.Add, () => Edit(() => new TurnoverForm(_storeId)), true);
            AddExport(view, "Cirolar");
        }

        protected override void LoadData()
        {
            GridHelper.Bind(grid, new TurnoverManager().GetTurnoversByStore(_storeId));
        }
    }
}
