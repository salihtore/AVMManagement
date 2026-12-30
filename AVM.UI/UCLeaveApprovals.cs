using AVM.Business;
using AVM.Core.Entities;
using DevExpress.XtraEditors;
using DevExpress.XtraGrid;
using DevExpress.XtraGrid.Views.Grid;

namespace AVM.UI
{
    /// <summary>
    /// İzin onayları. Mağaza verilirse o mağazanın, verilmezse AVM personelinin talepleri gösterilir.
    /// </summary>
    public class UCLeaveApprovals : ModulePage
    {
        private readonly int? _storeId;
        private readonly GridControl grid;
        private readonly GridView view;

        public UCLeaveApprovals(int? storeId = null)
        {
            _storeId = storeId;
            grid = CreateGrid(out view);
            AddAction("Onayla", Icons.Check, Approve, true);
            AddAction("Reddet", Icons.Cancel, Reject, iconColor: Theme.Danger);
        }

        protected override void LoadData()
        {
            var manager = new LeaveRequestManager();
            GridHelper.Bind(grid, _storeId.HasValue ? manager.GetRequestsByStore(_storeId.Value) : manager.GetAVMPersonnelRequests(), "Employee");
            view.Columns["EmployeeName"].VisibleIndex = 0;
        }

        private LeaveRequest GetPending()
        {
            var request = view.GetFocusedRow() as LeaveRequest;
            if (request == null) Msg.Warn("Lütfen listeden bir talep seçiniz.");
            else if (request.Status != "Pending") Msg.Info("Bu talep zaten sonuçlandırılmış.");
            else return request;
            return null;
        }

        private void Approve()
        {
            var request = GetPending();
            if (request != null && Msg.Confirm($"{request.EmployeeName} için {request.StartDate:dd.MM.yyyy} - {request.EndDate:dd.MM.yyyy} izni onaylansın mı?"))
                Run(() => new LeaveRequestManager().UpdateStatus(request.LeaveId, "Approved"));
        }

        private void Reject()
        {
            var request = GetPending();
            if (request == null) return;
            string reason = XtraInputBox.Show(FindForm(), "Red sebebini yazınız:", "Talebi Reddet", "");
            if (!string.IsNullOrWhiteSpace(reason))
                Run(() => new LeaveRequestManager().UpdateStatus(request.LeaveId, "Rejected", reason.Trim()));
        }
    }
}
