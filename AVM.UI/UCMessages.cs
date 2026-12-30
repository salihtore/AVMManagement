using System.Windows.Forms;
using AVM.Business;
using AVM.Core.Entities;
using DevExpress.XtraEditors;
using DevExpress.XtraGrid;
using DevExpress.XtraGrid.Views.Grid;

namespace AVM.UI
{
    /// <summary>Kullanıcının gelen ve gönderilen mesajları.</summary>
    public class UCMessages : ModulePage
    {
        private readonly int _userId;
        private readonly GridControl gridInbox, gridSent;
        private readonly GridView viewInbox;

        public UCMessages(int userId)
        {
            _userId = userId;
            var inbox = new CardPanel("Gelen Kutusu");
            var sent = new CardPanel("Gönderilenler");
            GridView viewSent;
            gridInbox = CreateGrid(inbox, out viewInbox);
            gridSent = CreateGrid(sent, out viewSent);
            Body.Controls.Add(CreateColumns(inbox, sent));

            viewInbox.DoubleClick += (s, e) => Read();
            viewSent.DoubleClick += (s, e) =>
            {
                var message = viewSent.GetFocusedRow() as AVM.Core.Entities.Message;
                if (message != null) XtraMessageBox.Show(message.Content, "Alıcı: " + message.ReceiverName, MessageBoxButtons.OK);
            };

            AddAction("Yeni Mesaj", Icons.Send, () => Edit(() => new MessageForm(_userId)), true);
            AddAction("Yanıtla", Icons.Mail, Reply);
            AddAction("Oku", Icons.View, Read);
        }

        protected override void LoadData()
        {
            var manager = new CommunicationManager();
            GridHelper.Bind(gridInbox, manager.GetMessagesForUser(_userId), "Sender", "Receiver", "ReceiverName");
            GridHelper.Bind(gridSent, manager.GetSentMessages(_userId), "Sender", "Receiver", "SenderName");
        }

        private AVM.Core.Entities.Message GetSelected()
        {
            var message = viewInbox.GetFocusedRow() as AVM.Core.Entities.Message;
            if (message == null) Msg.Warn("Lütfen gelen kutusundan bir mesaj seçiniz.");
            return message;
        }

        private void Read()
        {
            var message = GetSelected();
            if (message == null) return;
            XtraMessageBox.Show(message.Content, "Gönderen: " + message.SenderName, MessageBoxButtons.OK);
            if (!message.IsRead) Run(() => new CommunicationManager().MarkAsRead(message.MessageId, _userId));
        }

        private void Reply()
        {
            var message = GetSelected();
            if (message == null) return;
            Msg.Try(() => new CommunicationManager().MarkAsRead(message.MessageId, _userId));
            Edit(() => new MessageForm(_userId, message.SenderId));
            Run(() => { });
        }
    }
}
