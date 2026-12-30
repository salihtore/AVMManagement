using System;
using AVM.Business;
using AVM.Core.Entities;
using DevExpress.XtraEditors;

namespace AVM.UI
{
    /// <summary>Personelin izin talebi.</summary>
    public class LeaveRequestForm : DialogForm
    {
        private readonly int _employeeId;
        private readonly ComboBoxEdit cmbType;
        private readonly DateEdit dateStart, dateEnd;
        private readonly MemoEdit txtReason;

        public LeaveRequestForm(int employeeId) : base("İzin Talebi", "Talebiniz yönetici onayına gönderilir", Icons.Leave, "Talebi Gönder")
        {
            _employeeId = employeeId;
            cmbType = AddRow("İzin türü", Choice("Yıllık İzin", "Mazeret", "Hastalık", "Diğer"));
            dateStart = AddRow("Başlangıç", Date(DateTime.Today.AddDays(1)));
            dateEnd = AddRow("Bitiş", Date(DateTime.Today.AddDays(1)));
            txtReason = AddRow("Açıklama", new MemoEdit(), 80);
        }

        protected override void Save()
        {
            new LeaveRequestManager().AddRequest(new LeaveRequest
            {
                EmployeeId = _employeeId,
                LeaveType = cmbType.Text,
                StartDate = dateStart.DateTime,
                EndDate = dateEnd.DateTime,
                Reason = TextOrNull(txtReason),
                Status = "Pending",
                CreatedAt = DateTime.Now
            });
        }
    }
}
