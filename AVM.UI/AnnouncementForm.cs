using AVM.Business;
using DevExpress.XtraEditors;

namespace AVM.UI
{
    /// <summary>Yeni duyuru.</summary>
    public class AnnouncementForm : DialogForm
    {
        private readonly TextEdit txtTitle;
        private readonly MemoEdit txtContent;

        public AnnouncementForm() : base("Yeni Duyuru", "Tüm kullanıcıların ana sayfasında görünür", Icons.Announcement, "Yayınla")
        {
            txtTitle = AddRow("Başlık", new TextEdit());
            txtTitle.Properties.MaxLength = 100;
            txtContent = AddRow("İçerik", new MemoEdit(), 120);
        }

        protected override void Save()
        {
            new CommunicationManager().SendAnnouncement(txtTitle.Text, txtContent.Text);
        }
    }
}
