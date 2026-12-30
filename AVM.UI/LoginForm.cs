using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Linq;
using System.Windows.Forms;
using AVM.Business;
using AVM.Core;
using AVM.Core.Entities;
using DevExpress.XtraEditors;
using DevExpress.XtraEditors.Controls;

namespace AVM.UI
{
    /// <summary>Giriş ekranı: rol seçimi, kullanıcı adı ve şifre.</summary>
    public class LoginForm : XtraForm
    {
        private readonly TextEdit txtUsername = new TextEdit();
        private readonly ButtonEdit txtPassword = new ButtonEdit();
        private readonly CheckButton[] btnRoles;
        private readonly LabelControl lblError = new LabelControl();
        private readonly SimpleButton btnLogin;

        public LoginForm()
        {
            Text = "AVM Yönetim Sistemi";
            AutoScaleMode = AutoScaleMode.None;
            ClientSize = new Size(Theme.Px(900), Theme.Px(560));
            FormBorderStyle = FormBorderStyle.FixedSingle;
            MaximizeBox = false;
            StartPosition = FormStartPosition.CenterScreen;
            IconOptions.Icon = Theme.AppIcon;

            var panel = new Panel { Dock = DockStyle.Fill, BackColor = Theme.Surface };
            Controls.Add(panel);
            Controls.Add(new BrandPanel { Dock = DockStyle.Left, Width = Theme.Px(400) });

            AddLabel(panel, "Hoş geldiniz", 72, Theme.Font(20, FontStyle.Bold), Theme.Text);
            AddLabel(panel, "Devam etmek için giriş türünü seçip bilgilerinizi girin.", 112, Theme.Font(9.75f), Theme.Muted);

            btnRoles = new[] { AddRole(panel, 0, "Yönetici", Icons.Lock), AddRole(panel, 1, "Personel", Icons.Contact), AddRole(panel, 2, "Mağaza", Icons.Store) };
            btnRoles[0].Checked = true;

            AddLabel(panel, "Kullanıcı adı", 232, Theme.Font(9, FontStyle.Bold), Theme.Text);
            AddEditor(panel, txtUsername, "Kullanıcı adınız", 254);
            AddLabel(panel, "Şifre", 310, Theme.Font(9, FontStyle.Bold), Theme.Text);
            AddEditor(panel, txtPassword, "Şifreniz", 332);

            // Göz düğmesi: şifreyi göster / gizle
            txtPassword.Properties.UseSystemPasswordChar = true;
            var eye = txtPassword.Properties.Buttons[0];
            eye.Kind = ButtonPredefines.Glyph;
            eye.ImageOptions.Image = Theme.Glyph(Icons.View, 16, Theme.Muted);
            eye.ToolTip = "Şifreyi göster / gizle";
            txtPassword.ButtonClick += (s, e) => txtPassword.Properties.UseSystemPasswordChar = !txtPassword.Properties.UseSystemPasswordChar;

            lblError.AutoSizeMode = LabelAutoSizeMode.None;
            lblError.Bounds = new Rectangle(Theme.Px(60), Theme.Px(382), Theme.Px(380), Theme.Px(24));
            lblError.Appearance.ForeColor = Theme.Danger;
            panel.Controls.Add(lblError);

            btnLogin = ModulePage.CreateButton("Giriş Yap", null, true);
            btnLogin.Appearance.Font = Theme.Font(11, FontStyle.Bold);
            btnLogin.Bounds = new Rectangle(Theme.Px(60), Theme.Px(412), Theme.Px(380), Theme.Px(44));
            btnLogin.Click += btnLogin_Click;
            panel.Controls.Add(btnLogin);
            AcceptButton = btnLogin;

            txtUsername.TabIndex = 1;
            txtPassword.TabIndex = 2;
            btnLogin.TabIndex = 3;
        }

        protected override void OnShown(EventArgs e)
        {
            base.OnShown(e);
            txtUsername.Focus();
        }

        private static void AddLabel(Control parent, string text, int y, Font font, Color color)
        {
            var label = new LabelControl { Text = text, Location = new Point(Theme.Px(60), Theme.Px(y)) };
            label.Appearance.Font = font;
            label.Appearance.ForeColor = color;
            parent.Controls.Add(label);
        }

        private static void AddEditor(Control parent, TextEdit editor, string prompt, int y)
        {
            editor.Properties.AutoHeight = false;
            editor.Properties.Appearance.Font = Theme.Font(11);
            editor.Properties.NullValuePrompt = prompt;
            editor.Bounds = new Rectangle(Theme.Px(60), Theme.Px(y), Theme.Px(380), Theme.Px(40));
            parent.Controls.Add(editor);
        }

        private static CheckButton AddRole(Control parent, int index, string text, string icon)
        {
            var button = new CheckButton
            {
                Text = text, GroupIndex = 1, AllowAllUnchecked = false, TabStop = false, Cursor = Cursors.Hand,
                Bounds = new Rectangle(Theme.Px(60 + index * 130), Theme.Px(152), Theme.Px(120), Theme.Px(58))
            };
            button.ImageOptions.Location = ImageLocation.TopCenter;
            Action paint = () =>
            {
                button.Appearance.ForeColor = button.Checked ? Color.White : Theme.Text;
                button.Appearance.BackColor = button.Checked ? Theme.Primary : Theme.Surface;
                button.Appearance.Options.UseBackColor = button.Checked;
                button.Appearance.Options.UseForeColor = true;
                button.ImageOptions.Image = Theme.Glyph(icon, 18, button.Checked ? Color.White : Theme.Primary);
            };
            button.CheckedChanged += (s, e) => paint();
            paint();
            parent.Controls.Add(button);
            return button;
        }

        private void btnLogin_Click(object sender, EventArgs e)
        {
            lblError.Text = "";
            Cursor = Cursors.WaitCursor;
            try
            {
                var username = txtUsername.Text.Trim();
                if (username == "" || txtPassword.Text == "")
                {
                    lblError.Text = "Kullanıcı adı ve şifre boş bırakılamaz.";
                    return;
                }

                var user = new AuthManager().Login(username, txtPassword.Text);
                if (user == null)
                {
                    lblError.Text = "Kullanıcı adı veya şifre hatalı.";
                    return;
                }

                int selectedRole = Array.FindIndex(btnRoles, r => r.Checked) + 1;
                if (user.RoleId != selectedRole)
                {
                    lblError.Text = "Seçtiğiniz giriş türü hesabınızın yetkisiyle uyuşmuyor.";
                    return;
                }

                if (user.RoleId == UserManager.StoreRole && user.StoreId == null)
                {
                    lblError.Text = "Bu hesaba tanımlı bir mağaza yok. Yönetici ile iletişime geçin.";
                    return;
                }

                OpenPanel(user);
            }
            catch (Exception ex)
            {
                Msg.Warn("Veritabanına bağlanılamadı veya beklenmeyen bir hata oluştu:\n" + ex.GetBaseException().Message);
            }
            finally
            {
                Cursor = Cursors.Default;
            }
        }

        private void OpenPanel(User user)
        {
            Session.CurrentUser = user;
            ShellForm panel = user.RoleId == UserManager.AdminRole ? new AdminForm()
                : user.RoleId == UserManager.PersonnelRole ? (ShellForm)new PersonnelForm(user.UserId)
                : new TenantForm(user.StoreId.Value);

            panel.FormClosed += (s, e) =>
            {
                Session.CurrentUser = null;
                txtPassword.Text = "";
                Show();
                txtPassword.Focus();
            };
            panel.Show();
            Hide();
        }

        /// <summary>Soldaki tanıtım alanı.</summary>
        private class BrandPanel : Control
        {
            private static readonly string[] Lines = { "Kiralama ve sözleşme yönetimi", "Kira, gider ve ciro takibi", "Personel, vardiya ve izinler", "Teknik servis ve duyurular" };

            public BrandPanel()
            {
                SetStyle(ControlStyles.AllPaintingInWmPaint | ControlStyles.OptimizedDoubleBuffer | ControlStyles.UserPaint | ControlStyles.ResizeRedraw, true);
            }

            protected override void OnPaint(PaintEventArgs e)
            {
                var g = e.Graphics;
                g.SmoothingMode = SmoothingMode.AntiAlias;
                using (var brush = new LinearGradientBrush(ClientRectangle, Color.FromArgb(24, 40, 72), Theme.Sidebar, 60f)) g.FillRectangle(brush, ClientRectangle);
                using (var brush = new SolidBrush(Color.FromArgb(28, 96, 165, 250)))
                {
                    g.FillEllipse(brush, Theme.Px(250), Theme.Px(-90), Theme.Px(260), Theme.Px(260));
                    g.FillEllipse(brush, Theme.Px(-110), Theme.Px(420), Theme.Px(240), Theme.Px(240));
                }

                var box = new Rectangle(Theme.Px(48), Theme.Px(84), Theme.Px(64), Theme.Px(64));
                using (var path = Theme.RoundedRect(box, Theme.Px(16)))
                using (var brush = new SolidBrush(Theme.Primary)) g.FillPath(brush, path);
                Theme.DrawGlyph(g, Icons.Store, box, Theme.Px(36), Color.White);

                const TextFormatFlags flags = TextFormatFlags.Left | TextFormatFlags.VerticalCenter | TextFormatFlags.NoPadding;
                TextRenderer.DrawText(g, "AVM", Theme.Font(30, FontStyle.Bold), new Rectangle(box.Left, Theme.Px(172), Width, Theme.Px(52)), Color.White, flags);
                TextRenderer.DrawText(g, "Yönetim Sistemi", Theme.Font(20), new Rectangle(box.Left, Theme.Px(222), Width, Theme.Px(40)), Color.White, flags);
                for (int i = 0; i < Lines.Length; i++)
                {
                    int y = Theme.Px(300 + i * 34);
                    Theme.DrawGlyph(g, Icons.Check, new Rectangle(box.Left, y, Theme.Px(18), Theme.Px(24)), Theme.Px(14), Color.FromArgb(96, 165, 250));
                    TextRenderer.DrawText(g, Lines[i], Theme.Font(10), new Rectangle(box.Left + Theme.Px(30), y, Width, Theme.Px(24)), Theme.SidebarText, flags);
                }
            }
        }
    }
}
