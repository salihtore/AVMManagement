using System;
using System.Drawing;
using System.Windows.Forms;
using AVM.Business;
using DevExpress.XtraEditors;
using DevExpress.XtraGrid;
using DevExpress.XtraGrid.Views.Tile;

namespace AVM.UI
{
    /// <summary>Mağazaların kart görünümü.</summary>
    public class UCMagazalar : ModulePage
    {
        private readonly GridControl gridStores = new GridControl { Dock = DockStyle.Fill };
        private readonly TileView tileView;

        public UCMagazalar()
        {
            tileView = new TileView(gridStores);
            gridStores.MainView = tileView;
            SetupTiles();
            Body.Controls.Add(gridStores);

            AddAction("Yeni Mağaza", Icons.Add, () => Edit(() => new StoreForm(null)), true);
            AddAction("Sil", Icons.Delete, Delete, iconColor: Theme.Danger);
            AddAction("Kira Geçmişi", Icons.History, ShowRentHistory);
            AddAction("Düzenle", Icons.Edit, EditSelected);
            AddSearch(gridStores, "Mağaza, kiracı veya kategori ara...");
        }

        private void SetupTiles()
        {
            foreach (var field in new[] { "StoreName", "StoreCode", "Category", "Place", "TenantName", "State" })
                tileView.Columns.AddVisible(field);

            tileView.BorderStyle = DevExpress.XtraEditors.Controls.BorderStyles.NoBorder;
            tileView.OptionsFind.AllowFindPanel = false;
            tileView.OptionsTiles.Orientation = Orientation.Vertical;
            tileView.OptionsTiles.LayoutMode = TileViewLayoutMode.Default;
            tileView.OptionsTiles.RowCount = 0;
            tileView.OptionsTiles.ItemSize = new Size(Theme.Px(248), Theme.Px(136));
            tileView.OptionsTiles.IndentBetweenItems = Theme.Px(14);
            tileView.OptionsTiles.Padding = new Padding(Theme.Px(2), Theme.Px(4), 0, Theme.Px(4));
            tileView.OptionsTiles.HorizontalContentAlignment = DevExpress.Utils.HorzAlignment.Near;
            tileView.OptionsTiles.ItemPadding = new Padding(Theme.Px(16), Theme.Px(12), Theme.Px(16), Theme.Px(12));
            tileView.OptionsTiles.ItemBorderVisibility = TileItemBorderVisibility.Always;
            tileView.Appearance.EmptySpace.BackColor = Theme.Background;
            tileView.Appearance.EmptySpace.Options.UseBackColor = true;
            foreach (var item in new[] { tileView.Appearance.ItemNormal, tileView.Appearance.ItemHovered, tileView.Appearance.ItemFocused, tileView.Appearance.ItemPressed, tileView.Appearance.ItemSelected })
            {
                item.BackColor = Theme.Surface;
                item.BorderColor = item == tileView.Appearance.ItemNormal ? Theme.Border : Theme.Primary;
                item.Options.UseBackColor = item.Options.UseBorderColor = true;
            }

            AddElement("StoreName", TileItemContentAlignment.TopLeft, Theme.Font(12, FontStyle.Bold), Theme.Text, 0);
            AddElement("State", TileItemContentAlignment.TopRight, Theme.Font(9, FontStyle.Bold), Theme.Success, 0);
            AddElement("Category", TileItemContentAlignment.TopLeft, Theme.Font(9), Theme.Muted, Theme.Px(24));
            AddElement("TenantName", TileItemContentAlignment.BottomLeft, Theme.Font(9.75f), Theme.Text, -Theme.Px(20));
            AddElement("Place", TileItemContentAlignment.BottomLeft, Theme.Font(8.25f), Theme.Muted, 0);
            AddElement("StoreCode", TileItemContentAlignment.BottomRight, Theme.Font(9, FontStyle.Bold), Theme.Primary, 0);

            tileView.ItemCustomize += (s, e) =>
            {
                var store = tileView.GetRow(e.RowHandle) as StoreRow;
                if (store == null) return;
                e.Item.Elements[1].Appearance.Normal.ForeColor = store.State == "Dolu" ? Theme.Success : store.State == "Boş" ? Theme.Warning : Theme.Muted;
                if (store.State != "Dolu") e.Item.Elements[3].Appearance.Normal.ForeColor = Theme.Muted;
            };
            tileView.ItemDoubleClick += (s, e) => EditSelected();
        }

        private void AddElement(string field, TileItemContentAlignment alignment, Font font, Color color, int y)
        {
            var element = new TileViewItemElement { Column = tileView.Columns[field], TextAlignment = alignment, TextLocation = new Point(0, y) };
            element.Appearance.Normal.Font = font;
            element.Appearance.Normal.ForeColor = color;
            element.Appearance.Normal.Options.UseFont = element.Appearance.Normal.Options.UseForeColor = true;
            tileView.TileTemplate.Add(element);
        }

        protected override void LoadData()
        {
            gridStores.DataSource = new StoreManager().GetStoreList();
        }

        private void EditSelected()
        {
            int id;
            if (GridHelper.TryGetSelected(tileView, "StoreId", out id)) Edit(() => new StoreForm(id));
        }

        private void ShowRentHistory()
        {
            var store = tileView.GetFocusedRow() as StoreRow;
            if (store == null) return;
            using (var form = new StoreRentHistoryForm(store.StoreId, store.StoreName)) form.ShowDialog(FindForm());
        }

        private void Delete()
        {
            var store = tileView.GetFocusedRow() as StoreRow;
            if (store == null || !Msg.Confirm($"\"{store.StoreName}\" mağazasını silmek istiyor musunuz?")) return;
            Run(() =>
            {
                if (new StoreManager().DeleteStore(store.StoreId) == DeleteResult.Deactivated)
                    Msg.Info("Mağazanın geçmiş kayıtları olduğu için silinmedi, pasife alındı.");
            });
        }
    }
}
