using AVM.Business;
using DevExpress.XtraGrid;
using DevExpress.XtraGrid.Views.Grid;

namespace AVM.UI
{
    /// <summary>Duyuru yayınlama ve yayından kaldırma.</summary>
    public class UCAnnouncements : ModulePage
    {
        private readonly GridControl grid;
        private readonly GridView view;

        public UCAnnouncements()
        {
            grid = CreateGrid(out view);
            AddAction("Yeni Duyuru", Icons.Add, () => Edit(() => new AnnouncementForm()), true);
            AddAction("Yayından Kaldır", Icons.Delete, Remove, iconColor: Theme.Danger);
        }

        protected override void LoadData()
        {
            GridHelper.Bind(grid, new CommunicationManager().GetActiveAnnouncements(), "IsActive");
        }

        private void Remove()
        {
            int id;
            if (GridHelper.TryGetSelected(view, "AnnouncementId", out id) && Msg.Confirm("Seçili duyuru yayından kaldırılsın mı?"))
                Run(() => new CommunicationManager().DeleteAnnouncement(id));
        }
    }
}
