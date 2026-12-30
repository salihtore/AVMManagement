using AVM.Business;
using DevExpress.XtraEditors;

namespace AVM.UI
{
    /// <summary>Kira ödemesi alma.</summary>
    public class PaymentForm : DialogForm
    {
        private readonly RentRow _rent;
        private readonly SpinEdit numAmount;
        private readonly ComboBoxEdit cmbType;
        private readonly MemoEdit txtDescription;

        public PaymentForm(RentRow rent) : base("Ödeme Al", $"{rent.StoreName} - {rent.Period:MMMM yyyy}", Icons.Money, "Ödemeyi Kaydet")
        {
            _rent = rent;
            AddRow("Kiracı", new TextEdit { Text = rent.TenantName, ReadOnly = true, TabStop = false });
            AddRow("Kira / Ödenen", new TextEdit { Text = $"{rent.Amount:C2} / {rent.PaidAmount:C2}", ReadOnly = true, TabStop = false });
            AddRow("Gecikme bedeli", new TextEdit { Text = rent.LateFee.ToString("C2"), ReadOnly = true, TabStop = false });
            numAmount = AddRow("Ödenecek tutar", Money(rent.RemainingAmount));
            AddNote($"Kalan toplam borç {rent.RemainingAmount:C2}. Daha az girerseniz kısmi ödeme olarak kaydedilir.");
            cmbType = AddRow("Ödeme tipi", Choice("Banka Havalesi", "Nakit", "Kredi Kartı"));
            txtDescription = AddRow("Açıklama", new MemoEdit(), 60);
        }

        protected override void Save()
        {
            new RentManager().MakePayment(_rent.RentId, numAmount.Value, cmbType.Text, TextOrNull(txtDescription));
        }
    }
}
