using System;
using System.Linq;
using AVM.Business;
using AVM.Core.Entities;
using DevExpress.XtraEditors;

namespace AVM.UI
{
    /// <summary>
    /// Personel ekleme ve düzenleme. Mağaza verilirse personel o mağazaya aittir ve mağaza değiştirilemez.
    /// </summary>
    public class PersonnelEditForm : DialogForm
    {
        private readonly int? _employeeId;
        private readonly PersonnelManager _manager = new PersonnelManager();
        private readonly TextEdit txtFullName, txtPosition, txtPhone;
        private readonly SpinEdit numSalary;
        private readonly LookUpEdit cmbStore;
        private readonly TimeEdit timeStart, timeEnd;

        public PersonnelEditForm(int? employeeId = null, int? storeId = null)
            : base(employeeId.HasValue ? "Personeli Düzenle" : "Yeni Personel", "İletişim, görev yeri ve mesai bilgileri", Icons.Contact)
        {
            _employeeId = employeeId;
            var employee = employeeId.HasValue ? _manager.GetEmployeeById(employeeId.Value) : new Employee { StoreId = storeId };

            txtFullName = AddRow("Ad soyad", new TextEdit { Text = employee.FullName });
            txtPosition = AddRow("Pozisyon", new TextEdit { Text = employee.Position });
            txtPhone = AddRow("Telefon", new TextEdit { Text = employee.Phone });
            numSalary = AddRow("Maaş", Money(employee.Salary));

            var stores = new StoreManager().GetStoreList().Where(s => s.State != "Pasif" || s.StoreId == employee.StoreId)
                .Select(s => new { StoreId = (int?)s.StoreId, s.StoreName }).ToList();
            stores.Insert(0, new { StoreId = (int?)null, StoreName = "AVM Yönetimi" });
            cmbStore = AddRow("Görev yeri", LookUp(stores, "StoreId", "StoreName", "AVM Yönetimi"));
            cmbStore.EditValue = employee.StoreId;
            cmbStore.Enabled = storeId == null;

            timeStart = AddRow("Mesai başı", Time(ParseTime(employee.ShiftStart, 9)));
            timeEnd = AddRow("Mesai sonu", Time(ParseTime(employee.ShiftEnd, 18)));
        }

        private static TimeSpan ParseTime(string value, int defaultHour)
        {
            TimeSpan time;
            return TimeSpan.TryParse(value, out time) ? time : TimeSpan.FromHours(defaultHour);
        }

        protected override void Save()
        {
            var name = txtFullName.Text.Trim();
            var storeId = cmbStore.EditValue as int?;
            string start = timeStart.Time.ToString("HH:mm"), end = timeEnd.Time.ToString("HH:mm");

            if (_employeeId.HasValue)
                _manager.UpdateEmployee(_employeeId.Value, name, TextOrNull(txtPosition), numSalary.Value, TextOrNull(txtPhone), storeId, start, end);
            else
                _manager.AddEmployee(name, TextOrNull(txtPosition), numSalary.Value, TextOrNull(txtPhone), "Active", DateTime.Today, storeId, start, end);
        }
    }
}
