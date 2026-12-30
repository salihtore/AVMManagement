using System;
using System.Linq;
using AVM.Business;
using DevExpress.XtraEditors;

namespace AVM.UI
{
    /// <summary>Yeni mesaj veya yanıt.</summary>
    public class MessageForm : DialogForm
    {
        private readonly int _senderId;
        private readonly LookUpEdit cmbReceiver;
        private readonly MemoEdit txtContent;

        public MessageForm(int senderId, int? receiverId = null)
            : base(receiverId.HasValue ? "Yanıtla" : "Yeni Mesaj", "Mesaj, alıcının panelinde görünür", Icons.Send, "Gönder")
        {
            _senderId = senderId;
            var users = new CommunicationManager().GetRecipients(senderId)
                .Select(u => new { u.UserId, u.FullName, Role = UserManager.GetRoleName(u.RoleId) }).ToList();
            cmbReceiver = AddRow("Alıcı", LookUp(users, "UserId", "FullName", "Alıcı seçiniz", "Role"));
            cmbReceiver.EditValue = receiverId;
            txtContent = AddRow("Mesaj", new MemoEdit(), 130);
        }

        protected override void Save()
        {
            if (cmbReceiver.EditValue == null) throw new Exception("Lütfen alıcı seçiniz.");
            new CommunicationManager().SendMessage(_senderId, (int)cmbReceiver.EditValue, txtContent.Text);
        }
    }
}
