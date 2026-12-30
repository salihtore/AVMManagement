using AVM.Business;
using DevExpress.XtraGrid;
using DevExpress.XtraGrid.Views.Grid;

namespace AVM.UI
{
    /// <summary>Personelin kendi izin talepleri.</summary>
    public class UCLeaveRequests : ModulePage
    {
        private readonly int _employeeId;
        private readonly GridControl grid;

        public UCLeaveRequests(int employeeId)
        {
            _employeeId = employeeId;
            GridView view;
            grid = CreateGrid(out view);
            AddAction("İzin Talep Et", Icons.Add, () => Edit(() => new LeaveRequestForm(_employeeId)), true);
        }

        protected override void LoadData()
        {
            GridHelper.Bind(grid, new LeaveRequestManager().GetRequestsByEmployee(_employeeId), "Employee", "EmployeeName");
        }
    }
}
