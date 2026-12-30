using System;
using AVM.Business;
using DevExpress.XtraEditors;

namespace AVM.UI
{
    /// <summary>AVM personeline görev atama.</summary>
    public class TaskForm : DialogForm
    {
        private readonly LookUpEdit cmbEmployee;
        private readonly TextEdit txtTitle;
        private readonly MemoEdit txtDescription;

        public TaskForm() : base("Görev Ata", "Görev, personelin panelinde görünür", Icons.Task, "Görevi Ata")
        {
            cmbEmployee = AddRow("Personel", LookUp(new PersonnelManager().GetActiveAvmPersonnel(), "EmployeeId", "FullName", "Personel seçiniz", "Position"));
            txtTitle = AddRow("Başlık", new TextEdit());
            txtDescription = AddRow("Açıklama", new MemoEdit(), 90);
        }

        protected override void Save()
        {
            if (cmbEmployee.EditValue == null) throw new Exception("Lütfen personel seçiniz.");
            new TaskManager().AddTask((int)cmbEmployee.EditValue, txtTitle.Text, TextOrNull(txtDescription));
        }
    }
}
