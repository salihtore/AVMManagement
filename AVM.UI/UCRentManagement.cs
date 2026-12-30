using AVM.Business;
using DevExpress.XtraGrid;
using DevExpress.XtraGrid.Views.Grid;

namespace AVM.UI
{
    /// <summary>Kira tahakkuku ve ödeme alma.</summary>
    public class UCRentManagement : ModulePage
    {
        private readonly GridControl grid;
        private readonly GridView view;

        public UCRentManagement()
        {
            grid = CreateGrid(out view);
            view.DoubleClick += (s, e) => TakePayment();

            AddAction("Ödeme Al", Icons.Money, TakePayment, true);
            AddAction("Bu Ayın Kiralarını Oluştur", Icons.Calendar, Generate);
            AddExport(view, "Kira Ödemeleri");
            AddSearch(grid, "Mağaza, kiracı veya durum ara...");
        }

        protected override void LoadData()
        {
            GridHelper.Bind(grid, new RentManager().GetAllRentsDetailed());
        }

        private void Generate()
        {
            Run(() =>
            {
                int created = new RentManager().GenerateCurrentMonthRents();
                Msg.Info(created > 0 ? $"Bu ay için {created} kira kaydı oluşturuldu." : "Bu ayın kiraları zaten oluşturulmuş.");
            });
        }

        private void TakePayment()
        {
            var rent = view.GetFocusedRow() as RentRow;
            if (rent == null) Msg.Warn("Lütfen listeden bir kira kaydı seçiniz.");
            else if (rent.RemainingAmount <= 0) Msg.Info("Bu kiranın ödemesi tamamlanmış.");
            else Edit(() => new PaymentForm(rent));
        }
    }
}
