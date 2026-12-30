using System;
using AVM.Business;
using AVM.Core.Entities;
using DevExpress.XtraEditors;

namespace AVM.UI
{
    /// <summary>Günlük ciro bildirimi.</summary>
    public class TurnoverForm : DialogForm
    {
        private readonly int _storeId;
        private readonly DateEdit date;
        private readonly SpinEdit numAmount;

        public TurnoverForm(int storeId) : base("Ciro Bildir", "Her gün için tek bildirim yapılır", Icons.Chart)
        {
            _storeId = storeId;
            date = AddRow("Tarih", Date(DateTime.Today));
            numAmount = AddRow("Tutar", Money());
        }

        protected override void Save()
        {
            new TurnoverManager().AddTurnover(new Turnover { StoreId = _storeId, Date = date.DateTime, Amount = numAmount.Value, CreatedAt = DateTime.Now });
        }
    }
}
