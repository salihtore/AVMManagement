using System;
using AVM.Business;
using AVM.Core;
using AVM.Core.Entities;
using DevExpress.XtraGrid;
using DevExpress.XtraGrid.Views.Grid;

namespace AVM.UI
{
    /// <summary>Personel ana sayfası: sıradaki vardiya, açık görevler, mesajlar ve duyurular.</summary>
    public class UCPersonnelDashboard : ModulePage
    {
        private readonly Employee _employee;
        private readonly KpiCard cardShift, cardTasks, cardLeaves, cardMessages;
        private readonly GridControl gridAnnouncements;

        public UCPersonnelDashboard(Employee employee)
        {
            _employee = employee;
            cardShift = new KpiCard("Sıradaki Vardiya", Icons.Clock, Theme.Primary, () => Shell?.Open("Vardiya Takvimim"));
            cardTasks = new KpiCard("Açık Görev", Icons.Task, Theme.Warning, () => Shell?.Open("Görevlerim"));
            cardLeaves = new KpiCard("Bekleyen İzin Talebi", Icons.Leave, Theme.Purple, () => Shell?.Open("İzin İşlemleri"));
            cardMessages = new KpiCard("Okunmamış Mesaj", Icons.Mail, Theme.Success, () => Shell?.Open("Mesajlar"));

            var panel = new CardPanel("Duyurular") { Dock = System.Windows.Forms.DockStyle.Fill };
            GridView view;
            gridAnnouncements = CreateGrid(panel, out view);
            Body.Controls.Add(panel);
            Body.Controls.Add(CreateCardRow(cardShift, cardTasks, cardLeaves, cardMessages));
        }

        protected override void LoadData()
        {
            var communication = new CommunicationManager();
            int unread = Session.CurrentUser != null ? communication.GetUnreadCount(Session.CurrentUser.UserId) : 0;
            cardMessages.SetValue(unread.ToString(), unread > 0 ? "Okumak için tıklayın" : "Yeni mesajınız yok");
            GridHelper.Bind(gridAnnouncements, communication.GetActiveAnnouncements(), "IsActive");

            if (_employee == null)
            {
                foreach (var card in new[] { cardShift, cardTasks, cardLeaves }) card.SetValue("-", "Personel kaydınız bağlı değil");
                return;
            }

            var summary = new DashboardManager().GetEmployeeSummary(_employee.EmployeeId);
            var shift = summary.NextShift;
            if (shift == null) cardShift.SetValue("-", "Planlanmış vardiya yok");
            else
            {
                var day = shift.StartTime.Date == DateTime.Today ? "Bugün" : shift.StartTime.Date == DateTime.Today.AddDays(1) ? "Yarın" : shift.StartTime.ToString("d MMM");
                cardShift.SetValue(day + " " + shift.StartTime.ToString("HH:mm"), shift.Location + ", bitiş " + shift.EndTime.ToString("HH:mm"));
            }
            cardTasks.SetValue(summary.OpenTasks.ToString(), summary.OpenTasks > 0 ? "Tamamlanmayı bekliyor" : "Tüm görevler tamam");
            cardLeaves.SetValue(summary.PendingLeaves.ToString(), "Yönetici onayında");
        }
    }
}
