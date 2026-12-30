using AVM.Business;
using DevExpress.XtraGrid;
using DevExpress.XtraGrid.Views.Grid;

namespace AVM.UI
{
    /// <summary>Kiracılar ve sözleşmeleri.</summary>
    public class UCKiracilar : ModulePage
    {
        private readonly GridControl grid;
        private readonly GridView view;
        private readonly TenantManager _manager = new TenantManager();

        public UCKiracilar()
        {
            grid = CreateGrid(out view);
            view.DoubleClick += (s, e) => EditSelected();

            AddAction("Kiracı Ekle", Icons.Add, () => Edit(() => new TenantEditForm(null)), true);
            AddAction("Sözleşme Feshet", Icons.Cancel, Terminate, iconColor: Theme.Danger);
            AddAction("Sözleşme Ekle", Icons.Document, AddContract);
            AddAction("Düzenle", Icons.Edit, EditSelected);
            AddExport(view, "Kiracılar");
            AddSearch(grid, "Kiracılarda ara...");
        }

        protected override void LoadData()
        {
            GridHelper.Bind(grid, _manager.GetTenantList());
        }

        private void EditSelected()
        {
            int id;
            if (GridHelper.TryGetSelected(view, "TenantId", out id)) Edit(() => new TenantEditForm(id));
        }

        private void AddContract()
        {
            int id;
            string company;
            if (GridHelper.TryGetSelected(view, "TenantId", out id) && GridHelper.TryGetSelected(view, "CompanyName", out company))
                Edit(() => new ContractForm(id, company));
        }

        private void Terminate()
        {
            int id;
            if (!GridHelper.TryGetSelected(view, "TenantId", out id)) return;
            if (Msg.Confirm("Kiracının sözleşmesi bugün itibarıyla sonlandırılacak ve kiracı pasife alınacak. Onaylıyor musunuz?", "Sözleşme Feshi"))
                Run(() => _manager.TerminateContract(id));
        }
    }
}
