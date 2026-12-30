using AVM.Business;

namespace AVM.UI
{
    /// <summary>Yönetici paneli.</summary>
    public class AdminForm : ShellForm
    {
        private readonly NavButton _requests;
        private readonly NavButton _leaves;
        private readonly NavButton _messages;

        public AdminForm() : base("AVM Yönetim Sistemi - Yönetici Paneli", "Yönetici Paneli")
        {
            AddGroup("GENEL");
            AddPage("Ana Sayfa", "Gelir, gider, doluluk ve bekleyen işler", Icons.Home, () => new UCAnaSayfa());

            AddGroup("KİRALAMA");
            AddPage("Mağazalar", "Mağaza bilgileri ve kira geçmişi", Icons.Store, () => new UCMagazalar());
            AddPage("Kiracılar", "Kiracı firmalar ve sözleşmeleri", Icons.People, () => new UCKiracilar());

            AddGroup("FİNANS");
            AddPage("Kira Ödemeleri", "Aylık kiralar, ödemeler ve gecikme bedelleri", Icons.Money, () => new UCRentManagement());
            AddPage("Giderler", "AVM ortak giderleri", Icons.Expense, () => new UCExpenses());
            AddPage("Ciro Raporu", "Mağazaların bildirdiği cirolar", Icons.Chart, () => new UCAdminTurnovers());

            AddGroup("OPERASYON");
            AddPage("Personeller", "AVM ve mağaza personeli", Icons.Contact, () => new UCPersonnel());
            AddPage("Vardiya ve Görevler", "AVM personelinin vardiya ve görev atamaları", Icons.Task, () => new UCAdminAssignments());
            _leaves = AddPage("İzin Onayları", "AVM personelinin izin talepleri", Icons.Leave, () => new UCLeaveApprovals());
            _requests = AddPage("Gelen Talepler", "Mağazalardan gelen teknik servis talepleri", Icons.Repair, () => new UCAdminServiceRequests());

            AddGroup("İLETİŞİM VE SİSTEM");
            AddPage("Duyurular", "Tüm kullanıcılara yayınlanan duyurular", Icons.Announcement, () => new UCAnnouncements());
            _messages = AddMessagesPage();
            AddPage("Kullanıcılar", "Giriş hesapları, roller ve şifreler", Icons.Users, () => new UCUsers());
        }

        public override void RefreshBadges()
        {
            Msg.Try(() =>
            {
                var summary = new DashboardManager().GetAdminSummary(1);
                _requests.Badge = summary.PendingRequests;
                _leaves.Badge = summary.PendingLeaves;
                _messages.Badge = UnreadCount();
            });
        }
    }
}
