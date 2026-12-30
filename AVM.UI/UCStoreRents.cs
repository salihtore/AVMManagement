using AVM.Business;
using DevExpress.XtraGrid;
using DevExpress.XtraGrid.Views.Grid;

namespace AVM.UI
{
    /// <summary>Bir mağazanın kira geçmişi (mağaza panelinde).</summary>
    public class UCStoreRents : ModulePage
    {
        private readonly int _storeId;
        private readonly GridControl grid;

        public UCStoreRents(int storeId)
        {
            _storeId = storeId;
            GridView view;
            grid = CreateGrid(out view);
            AddExport(view, "Kira Geçmişi");
        }

        protected override void LoadData()
        {
            GridHelper.Bind(grid, new RentManager().GetRentsByStore(_storeId), "StoreName", "TenantName");
        }
    }
}
