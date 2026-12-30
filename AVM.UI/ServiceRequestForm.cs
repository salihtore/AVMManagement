using System;
using AVM.Business;
using AVM.Core.Entities;
using DevExpress.XtraEditors;

namespace AVM.UI
{
    /// <summary>Mağazanın yönetime ilettiği destek talebi.</summary>
    public class ServiceRequestForm : DialogForm
    {
        private readonly int _storeId;
        private readonly ComboBoxEdit cmbType;
        private readonly MemoEdit txtDescription;

        public ServiceRequestForm(int storeId) : base("Destek Talebi", "Talebiniz AVM yönetimine iletilir", Icons.Repair, "Talebi Gönder")
        {
            _storeId = storeId;
            cmbType = AddRow("Talep türü", Choice("Elektrik", "Mekanik", "Temizlik", "Güvenlik", "Diğer"));
            txtDescription = AddRow("Açıklama", new MemoEdit(), 110);
        }

        protected override void Save()
        {
            new ServiceRequestManager().AddRequest(new ServiceRequest
            {
                StoreId = _storeId,
                RequestType = cmbType.Text,
                Description = TextOrNull(txtDescription),
                Status = "Pending",
                CreatedAt = DateTime.Now
            });
        }
    }
}
