using System;
using AVM.Business;
using DevExpress.XtraEditors;

namespace AVM.UI
{
    /// <summary>AVM personeline vardiya ekleme.</summary>
    public class ShiftForm : DialogForm
    {
        private readonly LookUpEdit cmbEmployee;
        private readonly DateEdit date;
        private readonly TimeEdit timeStart, timeEnd;
        private readonly TextEdit txtLocation, txtNote;

        public ShiftForm() : base("Vardiya Ekle", "İzinli veya vardiyası çakışan personele vardiya yazılamaz", Icons.Calendar)
        {
            cmbEmployee = AddRow("Personel", LookUp(new PersonnelManager().GetActiveAvmPersonnel(), "EmployeeId", "FullName", "Personel seçiniz", "Position"));
            date = AddRow("Tarih", Date(DateTime.Today.AddDays(1)));
            timeStart = AddRow("Başlangıç", Time(TimeSpan.FromHours(9)));
            timeEnd = AddRow("Bitiş", Time(TimeSpan.FromHours(18)));
            AddNote("Bitiş saati başlangıçtan önceyse vardiya ertesi güne sarkar.");
            txtLocation = AddRow("Konum", new TextEdit());
            txtNote = AddRow("Not", new TextEdit());
        }

        protected override void Save()
        {
            if (cmbEmployee.EditValue == null) throw new Exception("Lütfen personel seçiniz.");
            var start = date.DateTime.Date + timeStart.Time.TimeOfDay;
            var end = date.DateTime.Date + timeEnd.Time.TimeOfDay;
            if (end <= start) end = end.AddDays(1);
            new ShiftManager().AddShift((int)cmbEmployee.EditValue, start, end, TextOrNull(txtLocation), TextOrNull(txtNote));
        }
    }
}
