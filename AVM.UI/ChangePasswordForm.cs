using System;
using AVM.Business;
using AVM.Core;
using DevExpress.XtraEditors;

namespace AVM.UI
{
    /// <summary>Oturum açan kullanıcının kendi şifresini değiştirmesi.</summary>
    public class ChangePasswordForm : DialogForm
    {
        private readonly TextEdit txtCurrent, txtNew, txtRepeat;

        public ChangePasswordForm() : base("Şifre Değiştir", Session.CurrentUser?.FullName, Icons.Lock)
        {
            txtCurrent = AddRow("Mevcut şifre", new TextEdit());
            txtNew = AddRow("Yeni şifre", new TextEdit());
            txtRepeat = AddRow("Yeni şifre (tekrar)", new TextEdit());
            AddNote($"Şifre en az {UserManager.MinPasswordLength} karakter olmalıdır.");
            foreach (var editor in new[] { txtCurrent, txtNew, txtRepeat }) editor.Properties.UseSystemPasswordChar = true;
        }

        protected override void Save()
        {
            if (txtNew.Text != txtRepeat.Text) throw new Exception("Yeni şifreler birbiriyle aynı değil.");
            new UserManager().ChangePassword(Session.CurrentUser.UserId, txtCurrent.Text, txtNew.Text);
            Msg.Info("Şifreniz değiştirildi.");
        }
    }
}
