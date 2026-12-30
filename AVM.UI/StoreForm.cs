using System;
using AVM.Business;
using AVM.Core.Entities;
using DevExpress.XtraEditors;

namespace AVM.UI
{
    /// <summary>Mağaza ekleme ve düzenleme.</summary>
    public class StoreForm : DialogForm
    {
        private readonly Store _store;
        private readonly TextEdit txtName, txtCode;
        private readonly ComboBoxEdit cmbCategory;
        private readonly SpinEdit numFloor, numArea;
        private readonly MemoEdit txtDescription;
        private readonly CheckEdit chkActive;

        public StoreForm(int? storeId)
            : base(storeId.HasValue ? "Mağazayı Düzenle" : "Yeni Mağaza", "Mağazanın konum ve kategori bilgileri", Icons.Store)
        {
            _store = storeId.HasValue ? new StoreManager().GetStore(storeId.Value) : new Store { SquareMeter = 100, CreatedAt = DateTime.Now };

            txtName = AddRow("Mağaza adı", new TextEdit { Text = _store.StoreName });
            txtCode = AddRow("Mağaza kodu", new TextEdit { Text = _store.StoreCode });
            cmbCategory = AddRow("Kategori", Choice("Giyim", "Teknoloji", "Yeme-İçme", "Çok Katlı", "Sağlık", "Kozmetik", "Eğlence", "Kiralık", "Diğer"));
            if (!string.IsNullOrEmpty(_store.Category))
            {
                if (!cmbCategory.Properties.Items.Contains(_store.Category)) cmbCategory.Properties.Items.Add(_store.Category);
                cmbCategory.EditValue = _store.Category;
            }
            numFloor = AddRow("Kat", Number(_store.FloorNumber, -5, 20));
            numArea = AddRow("Alan (m²)", Number(_store.SquareMeter, 0, 100000, 10, true));
            txtDescription = AddRow("Açıklama", new MemoEdit { Text = _store.Description }, 60);
            chkActive = AddRow("Durum", new CheckEdit { Text = "Aktif", Checked = _store.IsActive });
        }

        protected override void Save()
        {
            _store.StoreName = txtName.Text.Trim();
            _store.StoreCode = TextOrNull(txtCode);
            _store.Category = cmbCategory.Text;
            _store.FloorNumber = (int)numFloor.Value;
            _store.SquareMeter = numArea.Value;
            _store.Description = TextOrNull(txtDescription);
            _store.IsActive = chkActive.Checked;
            new StoreManager().SaveStore(_store);
        }
    }
}
