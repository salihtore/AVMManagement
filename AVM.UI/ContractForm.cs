using System;
using AVM.Business;
using DevExpress.XtraEditors;

namespace AVM.UI
{
    /// <summary>Kiracıya yeni kira sözleşmesi.</summary>
    public class ContractForm : DialogForm
    {
        private readonly int _tenantId;
        private readonly DateEdit dateStart, dateEnd;
        private readonly SpinEdit numRent, numDeposit, numPaymentDay, numRate;

        public ContractForm(int tenantId, string companyName) : base("Yeni Sözleşme", companyName, Icons.Document)
        {
            _tenantId = tenantId;
            dateStart = AddRow("Başlangıç", Date(DateTime.Today));
            dateEnd = AddRow("Bitiş", Date(DateTime.Today.AddYears(1)));
            numRent = AddRow("Aylık kira", Money());
            numDeposit = AddRow("Depozito", Money());
            numPaymentDay = AddRow("Ödeme günü", Number(1, 1, 28));
            numRate = AddRow("Ciro payı (%)", Number(0, 0, 100, 1, true));
            AddNote("0 bırakılırsa kira sabittir. Değer girilirse kira, aylık kira ile önceki ay cirosunun bu yüzdesinden büyük olanıdır.");
        }

        protected override void Save()
        {
            new TenantManager().AddContract(_tenantId, dateStart.DateTime, dateEnd.DateTime,
                numRent.Value, numDeposit.Value, (int)numPaymentDay.Value, numRate.Value);
        }
    }
}
