using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Text;
using System.Globalization;
using System.Threading;
using DevExpress.LookAndFeel;
using DevExpress.XtraEditors;

namespace AVM.UI
{
    /// <summary>
    /// Uygulamanın tek renk, yazı tipi ve ölçü kaynağı.
    /// </summary>
    internal static class Theme
    {
        public static readonly Color Sidebar = Color.FromArgb(17, 27, 46);
        public static readonly Color SidebarHover = Color.FromArgb(32, 45, 72);
        public static readonly Color SidebarText = Color.FromArgb(190, 201, 219);
        public static readonly Color SidebarMuted = Color.FromArgb(108, 124, 153);

        public static readonly Color Background = Color.FromArgb(243, 245, 249);
        public static readonly Color Surface = Color.White;
        public static readonly Color Border = Color.FromArgb(226, 232, 240);
        public static readonly Color Text = Color.FromArgb(30, 41, 59);
        public static readonly Color Muted = Color.FromArgb(100, 116, 139);

        public static readonly Color Primary = Color.FromArgb(37, 99, 235);
        public static readonly Color Success = Color.FromArgb(22, 163, 74);
        public static readonly Color Warning = Color.FromArgb(217, 119, 6);
        public static readonly Color Danger = Color.FromArgb(220, 38, 38);
        public static readonly Color Purple = Color.FromArgb(124, 58, 237);

        private static readonly Dictionary<string, Font> Fonts = new Dictionary<string, Font>();
        private static float _scale;
        private static Icon _appIcon;

        public static void Initialize()
        {
            var culture = CultureInfo.GetCultureInfo("tr-TR");
            Thread.CurrentThread.CurrentCulture = Thread.CurrentThread.CurrentUICulture = culture;
            CultureInfo.DefaultThreadCurrentCulture = CultureInfo.DefaultThreadCurrentUICulture = culture;

            WindowsFormsSettings.SetDPIAware();
            WindowsFormsSettings.EnableFormSkins();
            WindowsFormsSettings.DefaultFont = Font(9.75f);
            UserLookAndFeel.Default.SetSkinStyle(SkinStyle.WXI);
            TurkishLocalizer.Activate();
        }

        /// <summary>96 DPI'da verilen piksel ölçüsünü ekran ölçeğine çevirir.</summary>
        public static int Px(int value)
        {
            if (_scale == 0)
                using (var g = Graphics.FromHwnd(IntPtr.Zero)) _scale = g.DpiX / 96f;
            return (int)Math.Round(value * _scale);
        }

        public static Font Font(float size, FontStyle style = FontStyle.Regular)
        {
            var key = size + "|" + style;
            Font font;
            if (!Fonts.TryGetValue(key, out font)) Fonts[key] = font = new Font("Segoe UI", size, style);
            return font;
        }

        public static Color Tint(Color color, int percent = 12)
        {
            return Color.FromArgb(
                255 - (255 - color.R) * percent / 100,
                255 - (255 - color.G) * percent / 100,
                255 - (255 - color.B) * percent / 100);
        }

        public static GraphicsPath RoundedRect(Rectangle r, int radius)
        {
            int d = Math.Min(radius * 2, Math.Min(r.Width, r.Height));
            var path = new GraphicsPath();
            path.AddArc(r.X, r.Y, d, d, 180, 90);
            path.AddArc(r.Right - d, r.Y, d, d, 270, 90);
            path.AddArc(r.Right - d, r.Bottom - d, d, d, 0, 90);
            path.AddArc(r.X, r.Bottom - d, d, d, 90, 90);
            path.CloseFigure();
            return path;
        }

        /// <summary>
        /// Windows simge yazı tipinden tek renkli simge üretir (bkz. <see cref="Icons"/>).
        /// </summary>
        public static Bitmap Glyph(string icon, int size, Color color)
        {
            int px = Px(size);
            var bitmap = new Bitmap(px, px);
            using (var g = Graphics.FromImage(bitmap)) DrawGlyph(g, icon, new Rectangle(0, 0, px, px), px, color);
            return bitmap;
        }

        public static void DrawGlyph(Graphics g, string icon, Rectangle bounds, float pixelSize, Color color)
        {
            g.TextRenderingHint = TextRenderingHint.AntiAliasGridFit;
            using (var font = new Font("Segoe MDL2 Assets", pixelSize * 0.86f, GraphicsUnit.Pixel))
            using (var brush = new SolidBrush(color))
            using (var format = new StringFormat(StringFormat.GenericTypographic) { Alignment = StringAlignment.Center, LineAlignment = StringAlignment.Center, FormatFlags = StringFormatFlags.NoClip | StringFormatFlags.NoWrap })
                g.DrawString(icon, font, brush, bounds, format);
        }

        public static Icon AppIcon
        {
            get
            {
                if (_appIcon != null) return _appIcon;
                using (var bitmap = new Bitmap(32, 32))
                {
                    using (var g = Graphics.FromImage(bitmap))
                    using (var path = RoundedRect(new Rectangle(0, 0, 31, 31), 7))
                    using (var brush = new SolidBrush(Primary))
                    {
                        g.SmoothingMode = SmoothingMode.AntiAlias;
                        g.FillPath(brush, path);
                        DrawGlyph(g, Icons.Store, new Rectangle(0, 1, 32, 32), 21, Color.White);
                    }
                    return _appIcon = Icon.FromHandle(bitmap.GetHicon());
                }
            }
        }
    }

    /// <summary>Segoe MDL2 Assets yazı tipindeki simge kodları.</summary>
    internal static class Icons
    {
        public const string Home = "\uE80F", Store = "\uE719", People = "\uE716", Contact = "\uE77B", Money = "\uE8C7",
            Expense = "\uE8EF", Chart = "\uE9D2", Calendar = "\uE787", Task = "\uE9D5", Repair = "\uE90F", Leave = "\uE8F5",
            Announcement = "\uE789", Mail = "\uE715", Send = "\uE724", Lock = "\uE72E", Users = "\uE7EE", SignOut = "\uF3B1",
            Add = "\uE710", Edit = "\uE70F", Delete = "\uE74D", Check = "\uE73E", Cancel = "\uE711", History = "\uE81C",
            Document = "\uE8A5", Export = "\uEDE1", Clock = "\uE823", Down = "\uE70D", View = "\uE7B3", Up = "\uE74A";
    }
}
