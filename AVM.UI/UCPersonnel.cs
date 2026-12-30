using AVM.Business;
using DevExpress.XtraGrid;
using DevExpress.XtraGrid.Views.Grid;

namespace AVM.UI
{
    /// <summary>Personel listesi. Mağaza verilirse yalnızca o mağazanın personeli yönetilir.</summary>
    public class UCPersonnel : ModulePage
    {
        private readonly int? _storeId;
        private readonly GridControl grid;
        private readonly GridView view;
        private readonly PersonnelManager _manager = new PersonnelManager();

        public UCPersonnel(int? storeId = null)
        {
            _storeId = storeId;
            grid = CreateGrid(out view);
            view.DoubleClick += (s, e) => EditSelected();
            AddAction("Personel Ekle", Icons.Add, () => Edit(() => new PersonnelEditForm(null, _storeId)), true);
            AddAction("Sil", Icons.Delete, Delete, iconColor: Theme.Danger);
            AddAction("Düzenle", Icons.Edit, EditSelected);
            AddExport(view, "Personel Listesi");
        }

        protected override void LoadData()
        {
            GridHelper.Bind(grid, new PersonnelManager().GetEmployeeList(_storeId), _storeId.HasValue ? "StoreName" : "");
        }

        private void EditSelected()
        {
            int id;
            if (GridHelper.TryGetSelected(view, "EmployeeId", out id)) Edit(() => new PersonnelEditForm(id, _storeId));
        }

        private void Delete()
        {
            int id;
            if (!GridHelper.TryGetSelected(view, "EmployeeId", out id) || !Msg.Confirm("Bu personeli silmek istediğinize emin misiniz?")) return;
            Run(() =>
            {
                if (_manager.DeleteEmployee(id) == DeleteResult.Deactivated)
                    Msg.Info("Personelin geçmiş kayıtları olduğu için silinmedi, pasife alındı.");
            });
        }
    }
}
