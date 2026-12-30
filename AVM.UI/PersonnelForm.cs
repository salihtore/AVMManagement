using System;
using AVM.Business;
using AVM.Core.Entities;

namespace AVM.UI
{
    /// <summary>AVM personeli paneli. Vardiya, görev ve izinler kullanıcının bağlı olduğu personel kaydına aittir.</summary>
    public class PersonnelForm : ShellForm
    {
        private readonly Employee _employee;
        private readonly NavButton _tasks;
        private readonly NavButton _messages;

        public PersonnelForm(int userId) : base("Personel Paneli", "Personel Paneli")
        {
            _employee = new PersonnelManager().GetEmployeeByUserId(userId);

            AddGroup("GENEL");
            AddPage("Ana Sayfa", "Bugünkü özetiniz ve duyurular", Icons.Home, () => new UCPersonnelDashboard(_employee));

            AddGroup("ÇALIŞMA");
            AddPage("Vardiya Takvimim", "Yaklaşan vardiyalarınız", Icons.Calendar, () => new UCShifts(RequireEmployee()));
            _tasks = AddPage("Görevlerim", "Size atanan görevler", Icons.Task, () => new UCTasks(RequireEmployee()));
            AddPage("İzin İşlemleri", "İzin talepleriniz ve durumları", Icons.Leave, () => new UCLeaveRequests(RequireEmployee()));

            AddGroup("İLETİŞİM");
            _messages = AddMessagesPage();
        }

        private int RequireEmployee()
        {
            if (_employee == null) throw new Exception("Hesabınız bir personel kaydına bağlı değil. Lütfen yönetici ile iletişime geçin.");
            return _employee.EmployeeId;
        }

        public override void RefreshBadges()
        {
            Msg.Try(() =>
            {
                if (_employee != null) _tasks.Badge = new DashboardManager().GetEmployeeSummary(_employee.EmployeeId).OpenTasks;
                _messages.Badge = UnreadCount();
            });
        }
    }
}
