using AVM.Business;
using DevExpress.XtraGrid;
using DevExpress.XtraGrid.Views.Grid;

namespace AVM.UI
{
    /// <summary>Mağazalardan gelen teknik servis talepleri.</summary>
    public class UCAdminServiceRequests : ModulePage
    {
        private readonly GridControl grid;
        private readonly GridView view;

        public UCAdminServiceRequests()
        {
            grid = CreateGrid(out view);
            AddAction("Çözüldü Olarak İşaretle", Icons.Check, Resolve, true);
            AddExport(view, "Teknik Servis Talepleri");
            AddSearch(grid, "Taleplerde ara...");
        }

        protected override void LoadData()
        {
            GridHelper.Bind(grid, new ServiceRequestManager().GetAllRequestsDetailed());
        }

        private void Resolve()
        {
            int id;
            string status;
            if (!GridHelper.TryGetSelected(view, "RequestId", out id) || !GridHelper.TryGetSelected(view, "Status", out status)) return;
            if (status == "Resolved") Msg.Info("Bu talep zaten çözülmüş.");
            else if (Msg.Confirm("Bu talebi çözüldü olarak işaretlemek istiyor musunuz?"))
                Run(() => new ServiceRequestManager().UpdateStatus(id, "Resolved"));
        }
    }
}
