using System.Drawing;
using System.Windows.Forms;
using DevExpress.XtraEditors;

namespace AVM.UI
{
    /// <summary>Mağaza kartından açılan kira geçmişi penceresi.</summary>
    public class StoreRentHistoryForm : XtraForm
    {
        public StoreRentHistoryForm(int storeId, string storeName)
        {
            Text = $"{storeName} - Kira Geçmişi";
            AutoScaleMode = AutoScaleMode.None;
            ClientSize = new Size(Theme.Px(1000), Theme.Px(560));
            StartPosition = FormStartPosition.CenterParent;
            MinimizeBox = ShowInTaskbar = false;
            IconOptions.Icon = Theme.AppIcon;
            Controls.Add(new UCStoreRents(storeId));
        }
    }
}
