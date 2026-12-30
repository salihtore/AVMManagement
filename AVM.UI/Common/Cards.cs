using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Windows.Forms;

namespace AVM.UI
{
    /// <summary>
    /// Beyaz, yuvarlak köşeli içerik kutusu. Başlık verilirse üst kısımda gösterilir.
    /// </summary>
    internal class CardPanel : Panel
    {
        private readonly string _title;

        public CardPanel(string title = null)
        {
            _title = title;
            DoubleBuffered = true;
            ResizeRedraw = true;
            BackColor = Theme.Surface;
            int side = Theme.Px(14);
            Padding = new Padding(side, title == null ? side : Theme.Px(48), side, side);
        }

        protected override void OnPaintBackground(PaintEventArgs e)
        {
            CardPainter.Paint(e.Graphics, this);
            if (_title != null)
                TextRenderer.DrawText(e.Graphics, _title, Theme.Font(11, FontStyle.Bold),
                    new Rectangle(Theme.Px(18), 0, Width - Theme.Px(36), Theme.Px(48)), Theme.Text,
                    TextFormatFlags.VerticalCenter | TextFormatFlags.Left | TextFormatFlags.EndEllipsis);
        }
    }

    internal static class CardPainter
    {
        public static void Paint(Graphics g, Control control)
        {
            g.Clear(control.Parent != null ? control.Parent.BackColor : Theme.Background);
            g.SmoothingMode = SmoothingMode.AntiAlias;
            using (var path = Theme.RoundedRect(new Rectangle(0, 0, control.Width - 1, control.Height - 1), Theme.Px(10)))
            using (var fill = new SolidBrush(Theme.Surface))
            using (var pen = new Pen(Theme.Border))
            {
                g.FillPath(fill, path);
                g.DrawPath(pen, path);
            }
        }
    }

    /// <summary>
    /// Ana sayfalardaki gösterge kartı: simge, başlık, değer ve açıklama.
    /// </summary>
    internal class KpiCard : Control
    {
        private readonly string _title;
        private readonly string _icon;
        private Color _accent;
        private string _value = "-";
        private string _note = "";

        public KpiCard(string title, string icon, Color accent, Action onClick = null)
        {
            _title = title;
            _icon = icon;
            _accent = accent;
            SetStyle(ControlStyles.AllPaintingInWmPaint | ControlStyles.OptimizedDoubleBuffer | ControlStyles.UserPaint | ControlStyles.ResizeRedraw, true);
            Dock = DockStyle.Fill;
            if (onClick == null) return;
            Cursor = Cursors.Hand;
            Click += (s, e) => onClick();
        }

        public void SetValue(string value, string note, Color? accent = null)
        {
            _value = value;
            _note = note;
            if (accent.HasValue) _accent = accent.Value;
            Invalidate();
        }

        protected override void OnPaint(PaintEventArgs e)
        {
            var g = e.Graphics;
            CardPainter.Paint(g, this);

            int size = Theme.Px(46), left = Theme.Px(18);
            var circle = new Rectangle(left, (Height - size) / 2, size, size);
            using (var path = Theme.RoundedRect(circle, Theme.Px(12)))
            using (var brush = new SolidBrush(Theme.Tint(_accent))) g.FillPath(brush, path);
            Theme.DrawGlyph(g, _icon, circle, Theme.Px(24), _accent);

            int x = circle.Right + Theme.Px(14), width = Width - x - Theme.Px(10), top = (Height - Theme.Px(76)) / 2;
            const TextFormatFlags flags = TextFormatFlags.Left | TextFormatFlags.VerticalCenter | TextFormatFlags.EndEllipsis | TextFormatFlags.NoPadding;
            TextRenderer.DrawText(g, _title, Theme.Font(9), new Rectangle(x, top, width, Theme.Px(20)), Theme.Muted, flags);
            TextRenderer.DrawText(g, _value, Theme.Font(17, FontStyle.Bold), new Rectangle(x, top + Theme.Px(20), width, Theme.Px(36)), Theme.Text, flags);
            TextRenderer.DrawText(g, _note, Theme.Font(8.25f), new Rectangle(x, top + Theme.Px(57), width, Theme.Px(19)), Theme.Muted, flags);
        }
    }
}
