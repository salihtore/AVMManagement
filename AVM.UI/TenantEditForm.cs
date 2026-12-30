using System.Linq;
using AVM.Business;
using AVM.Core.Entities;
using DevExpress.XtraEditors;

namespace AVM.UI
{
    /// <summary>Kiracı ekleme ve düzenleme.</summary>
    public class TenantEditForm : DialogForm
    {
        private readonly Tenant _tenant;
        private readonly TextEdit txtCompany, txtContact, txtPhone, txtEmail, txtTaxOffice, txtTaxNumber;
        private readonly LookUpEdit cmbStore;
        private readonly CheckEdit chkActive;

        public TenantEditForm(int? tenantId)
            : base(tenantId.HasValue ? "Kiracıyı Düzenle" : "Yeni Kiracı", "Firma, iletişim ve vergi bilgileri", Icons.People)
        {
            _tenant = tenantId.HasValue ? new TenantManager().GetTenant(tenantId.Value) : new Tenant { Status = true };

            // Yeni kiracıya yalnızca boş mağazalar önerilir; düzenlemede kendi mağazası da listelenir.
            var stores = new StoreManager().GetStoreList().Where(s => s.State == "Boş" || s.StoreId == _tenant.StoreId).ToList();

            txtCompany = AddRow("Firma adı", new TextEdit { Text = _tenant.CompanyName });
            cmbStore = AddRow("Mağaza", LookUp(stores, "StoreId", "StoreName", "Mağaza seçiniz", "Place"));
            cmbStore.EditValue = _tenant.StoreId;
            txtContact = AddRow("Yetkili kişi", new TextEdit { Text = _tenant.ContactName });
            txtPhone = AddRow("Telefon", new TextEdit { Text = _tenant.ContactPhone });
            txtEmail = AddRow("E-posta", new TextEdit { Text = _tenant.Email });
            txtTaxOffice = AddRow("Vergi dairesi", new TextEdit { Text = _tenant.TaxOffice });
            txtTaxNumber = AddRow("Vergi no", new TextEdit { Text = _tenant.TaxNumber });
            chkActive = AddRow("Durum", new CheckEdit { Text = "Aktif", Checked = _tenant.Status });
        }

        protected override void Save()
        {
            _tenant.CompanyName = txtCompany.Text.Trim();
            _tenant.StoreId = cmbStore.EditValue as int?;
            _tenant.ContactName = TextOrNull(txtContact);
            _tenant.ContactPhone = TextOrNull(txtPhone);
            _tenant.Email = TextOrNull(txtEmail);
            _tenant.TaxOffice = TextOrNull(txtTaxOffice);
            _tenant.TaxNumber = TextOrNull(txtTaxNumber);
            _tenant.Status = chkActive.Checked;
            new TenantManager().SaveTenant(_tenant);
        }
    }
}
