using AVM.Business;
using DevExpress.XtraGrid;
using DevExpress.XtraGrid.Views.Grid;

namespace AVM.UI
{
    /// <summary>Personelin yaklaşan vardiyaları.</summary>
    public class UCShifts : ModulePage
    {
        private readonly int _employeeId;
        private readonly GridControl grid;

        public UCShifts(int employeeId)
        {
            _employeeId = employeeId;
            GridView view;
            grid = CreateGrid(out view);
        }

        protected override void LoadData()
        {
            GridHelper.Bind(grid, new ShiftManager().GetShiftsByEmployee(_employeeId));
        }
    }
}
