using AVM.Business;

namespace AVM.UI
{
    /// <summary>Mağaza müdürü paneli. Yalnızca verilen mağazanın kayıtlarını gösterir.</summary>
    public class TenantForm : ShellForm
    {
        private readonly int _storeId;
        private readonly NavButton _leaves;
        private readonly NavButton _messages;

        public TenantForm(int storeId) : this(storeId, new StoreManager().GetStore(storeId)?.StoreName) { }

        private TenantForm(int storeId, string storeName) : base("Mağaza Paneli - " + storeName, storeName + " Mağazası")
        {
            _storeId = storeId;

            AddGroup("GENEL");
            AddPage("Ana Sayfa", "Mağazanızın özeti ve duyurular", Icons.Home, () => new UCTenantDashboard(storeId));

            AddGroup("FİNANS");
            AddPage("Kira Geçmişi", "Kiralarınız, ödemeleriniz ve gecikme bedelleri", Icons.Money, () => new UCStoreRents(storeId));
            AddPage("Ciro Bildirimleri", "Günlük ciro girişi", Icons.Chart, () => new UCTurnover(storeId));

            AddGroup("OPERASYON");
            AddPage("Personel Listesi", "Mağazanızın çalışanları", Icons.Contact, () => new UCPersonnel(storeId));
            _leaves = AddPage("İzin Yönetimi", "Çalışanlarınızın izin talepleri", Icons.Leave, () => new UCLeaveApprovals(storeId));
            AddPage("Destek Talepleri", "Arıza ve destek talepleriniz", Icons.Repair, () => new UCServiceRequests(storeId));

            AddGroup("İLETİŞİM");
            _messages = AddMessagesPage();
        }

        public override void RefreshBadges()
        {
            Msg.Try(() =>
            {
                _leaves.Badge = new DashboardManager().GetStoreSummary(_storeId, 0).PendingLeaves;
                _messages.Badge = UnreadCount();
            });
        }
    }
}
