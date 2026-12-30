using System;
using System.Threading.Tasks;
using System.Windows.Forms;
using AVM.Business;

namespace AVM.UI
{
    internal static class Program
    {
        /// <summary>
        /// Uygulamanın başlangıç noktası.
        /// </summary>
        [STAThread]
        static void Main()
        {
            Application.EnableVisualStyles();
            Application.SetCompatibleTextRenderingDefault(false);
            Application.SetUnhandledExceptionMode(UnhandledExceptionMode.CatchException);
            Application.ThreadException += (s, e) => Msg.Warn("Beklenmeyen bir hata oluştu:\n" + e.Exception.GetBaseException().Message);
            Theme.Initialize();
            Task.Run(() => WarmUp());
            Application.Run(new LoginForm());
        }

        // Entity Framework'ün ilk sorgusu birkaç saniye sürer; kullanıcı giriş bilgilerini yazarken arka planda hazırlanır.
        private static void WarmUp()
        {
            try
            {
                new DashboardManager().GetAdminSummary();
                new RentManager().GetUnpaidRents();
            }
            catch (Exception)
            {
                // Veritabanına ulaşılamıyorsa hata, giriş denemesinde kullanıcıya gösterilir.
            }
        }
    }
}
