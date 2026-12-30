using System;
using System.Windows.Forms;
using DevExpress.XtraEditors;

namespace AVM.UI
{
    /// <summary>Kullanıcıya gösterilen bilgi, uyarı ve onay pencereleri.</summary>
    internal static class Msg
    {
        public static void Info(string text)
        {
            XtraMessageBox.Show(text, "Bilgi", MessageBoxButtons.OK, MessageBoxIcon.Information);
        }

        public static void Warn(string text)
        {
            XtraMessageBox.Show(text, "Uyarı", MessageBoxButtons.OK, MessageBoxIcon.Warning);
        }

        public static bool Confirm(string text, string title = "Onay")
        {
            return XtraMessageBox.Show(text, title, MessageBoxButtons.YesNo, MessageBoxIcon.Question) == DialogResult.Yes;
        }

        /// <summary>İşlemi çalıştırır; hata olursa kullanıcıya gösterir.</summary>
        public static bool Try(Action action)
        {
            try
            {
                action();
                return true;
            }
            catch (Exception ex)
            {
                Warn(ex.GetBaseException().Message);
                return false;
            }
        }
    }
}
