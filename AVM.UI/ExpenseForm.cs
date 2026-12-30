using System;
using AVM.Business;
using DevExpress.XtraEditors;

namespace AVM.UI
{
    /// <summary>Gider kaydı.</summary>
    public class ExpenseForm : DialogForm
    {
        private readonly LookUpEdit cmbCategory;
        private readonly SpinEdit numAmount;
        private readonly DateEdit date;
        private readonly MemoEdit txtDescription;

        public ExpenseForm() : base("Yeni Gider", "AVM ortak gideri", Icons.Expense)
        {
            cmbCategory = AddRow("Kategori", LookUp(new ExpenseManager().GetCategories(), "ExpenseCategoryId", "CategoryName", "Kategori seçiniz"));
            numAmount = AddRow("Tutar", Money());
            date = AddRow("Tarih", Date(DateTime.Today));
            txtDescription = AddRow("Açıklama", new MemoEdit(), 70);
        }

        protected override void Save()
        {
            if (cmbCategory.EditValue == null) throw new Exception("Lütfen kategori seçiniz.");
            new ExpenseManager().AddExpense((int)cmbCategory.EditValue, numAmount.Value, date.DateTime, TextOrNull(txtDescription));
        }
    }
}
