using AVM.Business;
using DevExpress.XtraGrid;
using DevExpress.XtraGrid.Views.Grid;

namespace AVM.UI
{
    /// <summary>Mağazanın destek talepleri.</summary>
    public class UCServiceRequests : ModulePage
    {
        private readonly int _storeId;
        private readonly GridControl grid;

        public UCServiceRequests(int storeId)
        {
            _storeId = storeId;
            GridView view;
            grid = CreateGrid(out view);
            AddAction("Talep Oluştur", Icons.Add, () => Edit(() => new ServiceRequestForm(_storeId)), true);
        }

        protected override void LoadData()
        {
            GridHelper.Bind(grid, new ServiceRequestManager().GetRequestsByStore(_storeId));
        }
    }
}
