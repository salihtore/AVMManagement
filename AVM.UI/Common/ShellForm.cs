using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Linq;
using System.Windows.Forms;
using AVM.Business;
using AVM.Core;
using AVM.Core.Entities;
using DevExpress.XtraEditors;

namespace AVM.UI
{
    /// <summary>
    /// Yönetici, mağaza ve personel panellerinin ortak penceresi: solda menü, üstte başlık, ortada sayfa.
    /// </summary>
    public class ShellForm : XtraForm
    {
        private readonly Panel _menu;
        private readonly Panel _content;
        private readonly ShellHeader _header;
        private readonly List<NavButton> _pages = new List<NavButton>();
        private NavButton _current;
        private int _groupCount;

        protected User CurrentUser { get { return Session.CurrentUser; } }

        protected ShellForm(string title, string panelName)
        {
            Text = title;
            AutoScaleMode = AutoScaleMode.None;
            ClientSize = new Size(Theme.Px(1280), Theme.Px(760));
            MinimumSize = new Size(Theme.Px(1024), Theme.Px(640));
            StartPosition = FormStartPosition.CenterScreen;
            WindowState = FormWindowState.Maximized;
            IconOptions.Icon = Theme.AppIcon;
            BackColor = Theme.Background;

            _content = new Panel { Dock = DockStyle.Fill, BackColor = Theme.Background };
            _header = new ShellHeader(CurrentUser) { Dock = DockStyle.Top, Height = Theme.Px(72) };
            _header.UserMenu.Items.Add("Şifre Değiştir", Theme.Glyph(Icons.Lock, 16, Theme.Text), (s, e) => { using (var f = new ChangePasswordForm()) f.ShowDialog(this); });
            _header.UserMenu.Items.Add("Çıkış Yap", Theme.Glyph(Icons.SignOut, 16, Theme.Text), (s, e) => Close());

            var sidebar = new Panel { Dock = DockStyle.Left, Width = Theme.Px(236), BackColor = Theme.Sidebar };
            _menu = new Panel { Dock = DockStyle.Fill, BackColor = Theme.Sidebar, Padding = new Padding(Theme.Px(10), Theme.Px(4), Theme.Px(10), 0) };
            _menu.Resize += (s, e) => LayoutMenu();
            var bottom = new Panel { Dock = DockStyle.Bottom, Height = Theme.Px(54), BackColor = Theme.Sidebar, Padding = new Padding(Theme.Px(10), Theme.Px(6), Theme.Px(10), Theme.Px(10)) };
            var logout = new NavButton("Çıkış Yap", Icons.SignOut) { Dock = DockStyle.Fill };
            logout.Click += (s, e) => Close();
            bottom.Controls.Add(logout);
            sidebar.Controls.Add(_menu);
            sidebar.Controls.Add(bottom);
            sidebar.Controls.Add(new BrandPanel(panelName) { Dock = DockStyle.Top, Height = Theme.Px(72) });

            Controls.Add(_content);
            Controls.Add(_header);
            Controls.Add(sidebar);
        }

        protected void AddGroup(string caption)
        {
            var label = new Label
            {
                Text = caption, Dock = DockStyle.Top, Height = Theme.Px(30), Font = Theme.Font(8, FontStyle.Bold), ForeColor = Theme.SidebarMuted,
                TextAlign = ContentAlignment.BottomLeft, Padding = new Padding(Theme.Px(10), 0, 0, Theme.Px(5))
            };
            _menu.Controls.Add(label);
            label.BringToFront();
            _groupCount++;
        }

        // Menü öğelerinin yüksekliğini pencereye göre ayarlar; kaydırma çubuğu yalnızca hiç sığmadığında çıkar.
        private void LayoutMenu()
        {
            if (_pages.Count == 0) return;
            int free = _menu.Height - _menu.Padding.Vertical - _groupCount * Theme.Px(30);
            int height = Math.Max(Theme.Px(28), Math.Min(Theme.Px(38), free / _pages.Count));
            _menu.AutoScroll = height * _pages.Count > free;
            if (height == _pages[0].Height) return;
            _menu.SuspendLayout();
            foreach (var page in _pages) page.Height = height;
            _menu.ResumeLayout();
        }

        internal NavButton AddPage(string title, string subtitle, string icon, Func<ModulePage> create)
        {
            var button = new NavButton(title, icon) { Dock = DockStyle.Top, Height = Theme.Px(38), Subtitle = subtitle, Create = create };
            button.Click += (s, e) => Open(button);
            _pages.Add(button);
            _menu.Controls.Add(button);
            button.BringToFront();
            LayoutMenu();
            return button;
        }

        internal IEnumerable<string> PageTitles { get { return _pages.Select(p => p.Text); } }

        /// <summary>Menüdeki sayfayı başlığına göre açar.</summary>
        public void Open(string title)
        {
            var button = _pages.FirstOrDefault(p => p.Text == title);
            if (button != null) Open(button);
        }

        private void Open(NavButton button)
        {
            Cursor = Cursors.WaitCursor;
            try
            {
                Msg.Try(() =>
                {
                    var page = button.Create();
                    while (_content.Controls.Count > 0) _content.Controls[0].Dispose();
                    if (_current != null) _current.Selected = false;
                    _current = button;
                    button.Selected = true;
                    _header.SetTitle(button.Text, button.Subtitle);
                    _content.Controls.Add(page);
                });
                RefreshBadges();
            }
            finally
            {
                Cursor = Cursors.Default;
            }
        }

        /// <summary>Menüdeki sayı rozetlerini günceller (okunmamış mesaj, bekleyen talep...).</summary>
        public virtual void RefreshBadges() { }

        protected override void OnShown(EventArgs e)
        {
            base.OnShown(e);
            if (_current == null && _pages.Count > 0) Open(_pages[0]);
        }

        /// <summary>Mesajlar sayfasını ekler; üç panelde de aynıdır.</summary>
        internal NavButton AddMessagesPage()
        {
            int userId = CurrentUser != null ? CurrentUser.UserId : 0;
            return AddPage("Mesajlar", "Gelen ve gönderilen mesajlar", Icons.Mail, () => new UCMessages(userId));
        }

        protected int UnreadCount()
        {
            return CurrentUser == null ? 0 : new CommunicationManager().GetUnreadCount(CurrentUser.UserId);
        }

        private class BrandPanel : Control
        {
            private readonly string _panelName;

            public BrandPanel(string panelName)
            {
                _panelName = panelName;
                SetStyle(ControlStyles.AllPaintingInWmPaint | ControlStyles.OptimizedDoubleBuffer | ControlStyles.UserPaint | ControlStyles.ResizeRedraw, true);
            }

            protected override void OnPaint(PaintEventArgs e)
            {
                var g = e.Graphics;
                g.Clear(Theme.Sidebar);
                g.SmoothingMode = SmoothingMode.AntiAlias;
                var box = new Rectangle(Theme.Px(18), Theme.Px(17), Theme.Px(38), Theme.Px(38));
                using (var path = Theme.RoundedRect(box, Theme.Px(10)))
                using (var brush = new SolidBrush(Theme.Primary)) g.FillPath(brush, path);
                Theme.DrawGlyph(g, Icons.Store, box, Theme.Px(21), Color.White);
                int x = box.Right + Theme.Px(12), width = Width - x;
                TextRenderer.DrawText(g, "AVM Yönetim", Theme.Font(12, FontStyle.Bold), new Rectangle(x, box.Top - Theme.Px(3), width, Theme.Px(24)), Color.White, TextFormatFlags.Left | TextFormatFlags.VerticalCenter | TextFormatFlags.NoPadding);
                TextRenderer.DrawText(g, _panelName, Theme.Font(8.25f), new Rectangle(x, box.Top + Theme.Px(21), width, Theme.Px(18)), Theme.SidebarMuted, TextFormatFlags.Left | TextFormatFlags.VerticalCenter | TextFormatFlags.NoPadding | TextFormatFlags.EndEllipsis);
            }
        }
    }

    /// <summary>Sol menü öğesi.</summary>
    internal class NavButton : Control
    {
        private readonly string _icon;
        private bool _hover;
        private bool _selected;
        private int _badge;

        public NavButton(string text, string icon)
        {
            Text = text;
            _icon = icon;
            Cursor = Cursors.Hand;
            BackColor = Theme.Sidebar;
            SetStyle(ControlStyles.AllPaintingInWmPaint | ControlStyles.OptimizedDoubleBuffer | ControlStyles.UserPaint | ControlStyles.ResizeRedraw, true);
        }

        public string Subtitle { get; set; }
        public Func<ModulePage> Create { get; set; }
        public bool Selected { get { return _selected; } set { _selected = value; Invalidate(); } }
        public int Badge { get { return _badge; } set { _badge = value; Invalidate(); } }

        protected override void OnMouseEnter(EventArgs e) { base.OnMouseEnter(e); _hover = true; Invalidate(); }
        protected override void OnMouseLeave(EventArgs e) { base.OnMouseLeave(e); _hover = false; Invalidate(); }

        protected override void OnPaint(PaintEventArgs e)
        {
            var g = e.Graphics;
            g.Clear(BackColor);
            g.SmoothingMode = SmoothingMode.AntiAlias;
            if (_selected || _hover)
                using (var path = Theme.RoundedRect(new Rectangle(0, Theme.Px(1), Width - 1, Height - Theme.Px(3)), Theme.Px(8)))
                using (var brush = new SolidBrush(_selected ? Theme.Primary : Theme.SidebarHover)) g.FillPath(brush, path);

            var color = _selected || _hover ? Color.White : Theme.SidebarText;
            Theme.DrawGlyph(g, _icon, new Rectangle(Theme.Px(10), 0, Theme.Px(20), Height), Theme.Px(18), color);
            TextRenderer.DrawText(g, Text, Theme.Font(9.75f), new Rectangle(Theme.Px(40), 0, Width - Theme.Px(40), Height), color, TextFormatFlags.Left | TextFormatFlags.VerticalCenter | TextFormatFlags.NoPadding);

            if (_badge <= 0) return;
            var text = _badge > 99 ? "99+" : _badge.ToString();
            int width = Math.Max(Theme.Px(20), TextRenderer.MeasureText(text, Theme.Font(8, FontStyle.Bold)).Width);
            var pill = new Rectangle(Width - width - Theme.Px(10), (Height - Theme.Px(18)) / 2, width, Theme.Px(18));
            using (var path = Theme.RoundedRect(pill, Theme.Px(9)))
            using (var brush = new SolidBrush(Theme.Danger)) g.FillPath(brush, path);
            TextRenderer.DrawText(g, text, Theme.Font(8, FontStyle.Bold), pill, Color.White, TextFormatFlags.HorizontalCenter | TextFormatFlags.VerticalCenter | TextFormatFlags.NoPadding);
        }
    }

    /// <summary>Sayfa başlığı ve sağda oturum açan kullanıcı.</summary>
    internal class ShellHeader : Control
    {
        private readonly string _userName;
        private readonly string _roleName;
        private string _title = "";
        private string _subtitle = "";
        private Rectangle _userArea;

        public ContextMenuStrip UserMenu { get; } = new ContextMenuStrip { Font = Theme.Font(9.75f) };

        public ShellHeader(User user)
        {
            _userName = user != null ? user.FullName : "Kullanıcı";
            _roleName = user != null ? UserManager.GetRoleName(user.RoleId) : "";
            SetStyle(ControlStyles.AllPaintingInWmPaint | ControlStyles.OptimizedDoubleBuffer | ControlStyles.UserPaint | ControlStyles.ResizeRedraw, true);
        }

        public void SetTitle(string title, string subtitle)
        {
            _title = title;
            _subtitle = subtitle;
            Invalidate();
        }

        protected override void OnMouseMove(MouseEventArgs e)
        {
            base.OnMouseMove(e);
            Cursor = _userArea.Contains(e.Location) ? Cursors.Hand : Cursors.Default;
        }

        protected override void OnMouseClick(MouseEventArgs e)
        {
            base.OnMouseClick(e);
            if (_userArea.Contains(e.Location)) UserMenu.Show(this, new Point(_userArea.Right, _userArea.Bottom), ToolStripDropDownDirection.BelowLeft);
        }

        protected override void Dispose(bool disposing)
        {
            if (disposing) UserMenu.Dispose();
            base.Dispose(disposing);
        }

        protected override void OnPaint(PaintEventArgs e)
        {
            var g = e.Graphics;
            g.Clear(Theme.Surface);
            g.SmoothingMode = SmoothingMode.AntiAlias;
            using (var pen = new Pen(Theme.Border)) g.DrawLine(pen, 0, Height - 1, Width, Height - 1);

            const TextFormatFlags left = TextFormatFlags.Left | TextFormatFlags.VerticalCenter | TextFormatFlags.NoPadding | TextFormatFlags.EndEllipsis;
            int textWidth = Math.Max(TextRenderer.MeasureText(_userName, Theme.Font(9.75f, FontStyle.Bold)).Width, TextRenderer.MeasureText(_roleName, Theme.Font(8.25f)).Width);
            int avatar = Theme.Px(38), arrow = Theme.Px(22);
            _userArea = new Rectangle(Width - Theme.Px(24) - avatar - Theme.Px(10) - textWidth - arrow, Theme.Px(12), avatar + Theme.Px(10) + textWidth + arrow, Theme.Px(48));

            var circle = new Rectangle(_userArea.Left, (Height - avatar) / 2, avatar, avatar);
            using (var brush = new SolidBrush(Theme.Tint(Theme.Primary, 16))) g.FillEllipse(brush, circle);
            TextRenderer.DrawText(g, Initials(_userName), Theme.Font(10, FontStyle.Bold), circle, Theme.Primary, TextFormatFlags.HorizontalCenter | TextFormatFlags.VerticalCenter | TextFormatFlags.NoPadding);
            int x = circle.Right + Theme.Px(10);
            TextRenderer.DrawText(g, _userName, Theme.Font(9.75f, FontStyle.Bold), new Rectangle(x, Theme.Px(16), textWidth, Theme.Px(21)), Theme.Text, left);
            TextRenderer.DrawText(g, _roleName, Theme.Font(8.25f), new Rectangle(x, Theme.Px(37), textWidth, Theme.Px(18)), Theme.Muted, left);
            Theme.DrawGlyph(g, Icons.Down, new Rectangle(x + textWidth, 0, arrow, Height), Theme.Px(11), Theme.Muted);

            int width = _userArea.Left - Theme.Px(48);
            TextRenderer.DrawText(g, _title, Theme.Font(15, FontStyle.Bold), new Rectangle(Theme.Px(24), Theme.Px(11), width, Theme.Px(30)), Theme.Text, left);
            TextRenderer.DrawText(g, _subtitle, Theme.Font(9), new Rectangle(Theme.Px(24), Theme.Px(41), width, Theme.Px(20)), Theme.Muted, left);
        }

        private static string Initials(string name)
        {
            var parts = name.Split(new[] { ' ' }, StringSplitOptions.RemoveEmptyEntries).Where(p => char.IsLetter(p[0])).ToArray();
            return parts.Length == 0 ? "?" : parts.Length == 1 ? parts[0].Substring(0, 1) : parts[0].Substring(0, 1) + parts[1].Substring(0, 1);
        }
    }
}
