using AVM.Business;
using DevExpress.XtraGrid;
using DevExpress.XtraGrid.Views.Grid;

namespace AVM.UI
{
    /// <summary>Giriş hesaplarının yönetimi.</summary>
    public class UCUsers : ModulePage
    {
        private readonly GridControl grid;
        private readonly GridView view;

        public UCUsers()
        {
            grid = CreateGrid(out view);
            view.DoubleClick += (s, e) => EditSelected();
            AddAction("Kullanıcı Ekle", Icons.Add, () => Edit(() => new UserForm(null)), true);
            AddAction("Düzenle / Şifre Sıfırla", Icons.Edit, EditSelected);
            AddSearch(grid, "Kullanıcılarda ara...");
        }

        protected override void LoadData()
        {
            GridHelper.Bind(grid, new UserManager().GetUserList());
        }

        private void EditSelected()
        {
            int id;
            if (GridHelper.TryGetSelected(view, "UserId", out id)) Edit(() => new UserForm(id));
        }
    }
}
