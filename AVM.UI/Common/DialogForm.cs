using System;
using System.Collections.Generic;
using System.Drawing;
using System.Windows.Forms;
using DevExpress.XtraEditors;
using DevExpress.XtraEditors.Controls;

namespace AVM.UI
{
    /// <summary>
    /// Kayıt pencerelerinin tabanı: başlık, etiketli alanlar ve Kaydet/İptal düğmeleri.
    /// </summary>
    public class DialogForm : XtraForm
    {
        private readonly Panel _body = new Panel { Dock = DockStyle.Fill, BackColor = Theme.Surface };
        private int _y = Theme.Px(20);

        protected SimpleButton SaveButton { get; }

        protected DialogForm(string title, string subtitle, string icon, string saveText = "Kaydet")
        {
            Text = title;
            AutoScaleMode = AutoScaleMode.None;
            FormBorderStyle = FormBorderStyle.FixedDialog;
            StartPosition = FormStartPosition.CenterParent;
            MaximizeBox = MinimizeBox = ShowInTaskbar = false;
            IconOptions.Icon = Theme.AppIcon;

            var header = new Panel { Dock = DockStyle.Top, Height = Theme.Px(76), BackColor = Theme.Surface };
            header.Paint += (s, e) =>
            {
                var box = new Rectangle(Theme.Px(24), Theme.Px(16), Theme.Px(44), Theme.Px(44));
                e.Graphics.SmoothingMode = System.Drawing.Drawing2D.SmoothingMode.AntiAlias;
                using (var path = Theme.RoundedRect(box, Theme.Px(12)))
                using (var brush = new SolidBrush(Theme.Tint(Theme.Primary))) e.Graphics.FillPath(brush, path);
                Theme.DrawGlyph(e.Graphics, icon, box, Theme.Px(22), Theme.Primary);
                int x = box.Right + Theme.Px(14), width = header.Width - x - Theme.Px(16);
                TextRenderer.DrawText(e.Graphics, title, Theme.Font(13, FontStyle.Bold), new Rectangle(x, box.Top - Theme.Px(3), width, Theme.Px(28)), Theme.Text, TextFormatFlags.Left | TextFormatFlags.VerticalCenter | TextFormatFlags.EndEllipsis);
                TextRenderer.DrawText(e.Graphics, subtitle, Theme.Font(9), new Rectangle(x, box.Top + Theme.Px(25), width, Theme.Px(20)), Theme.Muted, TextFormatFlags.Left | TextFormatFlags.VerticalCenter | TextFormatFlags.EndEllipsis);
                using (var pen = new Pen(Theme.Border)) e.Graphics.DrawLine(pen, 0, header.Height - 1, header.Width, header.Height - 1);
            };

            var footer = new FlowLayoutPanel
            {
                Dock = DockStyle.Bottom, Height = Theme.Px(66), FlowDirection = FlowDirection.RightToLeft,
                Padding = new Padding(0, Theme.Px(14), Theme.Px(24), 0), BackColor = Theme.Background
            };
            SaveButton = ModulePage.CreateButton(saveText, Icons.Check, true);
            SaveButton.Margin = new Padding(Theme.Px(10), 0, 0, 0);
            SaveButton.Click += (s, e) => { if (Msg.Try(Save)) DialogResult = DialogResult.OK; };
            var cancel = ModulePage.CreateButton("İptal", null, false);
            cancel.Width = Theme.Px(90);
            cancel.Margin = Padding.Empty;
            cancel.DialogResult = DialogResult.Cancel;
            footer.Controls.Add(SaveButton);
            footer.Controls.Add(cancel);

            Controls.Add(_body);
            Controls.Add(header);
            Controls.Add(footer);
            AcceptButton = SaveButton;
            CancelButton = cancel;
        }

        /// <summary>Alanları doğrular ve kaydeder; hata varsa istisna fırlatır.</summary>
        protected virtual void Save() { }

        protected T AddRow<T>(string caption, T editor, int height = 0) where T : Control
        {
            var label = new LabelControl { Text = caption, Location = new Point(Theme.Px(26), _y + Theme.Px(7)) };
            label.Appearance.ForeColor = Theme.Muted;
            label.Appearance.Options.UseForeColor = true;
            _body.Controls.Add(label);

            var memo = editor as MemoEdit;
            if (memo != null) memo.Properties.ScrollBars = ScrollBars.None;
            editor.Location = new Point(Theme.Px(170), _y + (editor is CheckEdit ? Theme.Px(5) : 0));
            editor.Width = Theme.Px(300);
            if (height > 0) editor.Height = Theme.Px(height);
            editor.TabIndex = _body.Controls.Count;
            _body.Controls.Add(editor);
            _y += Math.Max(editor.Height, Theme.Px(30)) + Theme.Px(12);
            UpdateSize();
            return editor;
        }

        protected LabelControl AddNote(string text)
        {
            var note = new LabelControl { Text = text, AutoSizeMode = LabelAutoSizeMode.Vertical, Location = new Point(Theme.Px(170), _y - Theme.Px(4)), Width = Theme.Px(300) };
            note.Appearance.Font = Theme.Font(8.25f);
            note.Appearance.ForeColor = Theme.Muted;
            note.Appearance.TextOptions.WordWrap = DevExpress.Utils.WordWrap.Wrap;
            _body.Controls.Add(note);
            var lines = TextRenderer.MeasureText(text, note.Appearance.Font, new Size(note.Width, 0), TextFormatFlags.WordBreak);
            _y += lines.Height + Theme.Px(10);
            UpdateSize();
            return note;
        }

        private void UpdateSize()
        {
            ClientSize = new Size(Theme.Px(496), Theme.Px(76 + 66) + _y + Theme.Px(10));
        }

        // --- Hazır alanlar ---

        protected static SpinEdit Money(decimal value = 0)
        {
            var editor = Number(value, 0, 999999999, 1000, true);
            editor.Properties.Mask.EditMask = "c2";
            editor.Properties.Mask.UseMaskAsDisplayFormat = true;
            return editor;
        }

        protected static SpinEdit Number(decimal value, decimal min, decimal max, decimal increment = 1, bool decimals = false)
        {
            var editor = new SpinEdit();
            editor.Properties.IsFloatValue = decimals;
            editor.Properties.MinValue = min;
            editor.Properties.MaxValue = max;
            editor.Properties.Increment = increment;
            editor.Value = value;
            return editor;
        }

        protected static DateEdit Date(DateTime value)
        {
            return new DateEdit { DateTime = value };
        }

        protected static TimeEdit Time(TimeSpan value)
        {
            var editor = new TimeEdit { Time = DateTime.Today + value };
            editor.Properties.Mask.EditMask = "HH:mm";
            editor.Properties.Mask.UseMaskAsDisplayFormat = true;
            return editor;
        }

        protected static ComboBoxEdit Choice(params string[] items)
        {
            var editor = new ComboBoxEdit();
            editor.Properties.Items.AddRange(items);
            editor.Properties.TextEditStyle = TextEditStyles.DisableTextEditor;
            editor.SelectedIndex = 0;
            return editor;
        }

        protected static LookUpEdit LookUp<T>(IList<T> data, string value, string display, string prompt, string secondColumn = null)
        {
            var editor = new LookUpEdit();
            editor.Properties.DataSource = data;
            editor.Properties.ValueMember = value;
            editor.Properties.DisplayMember = display;
            editor.Properties.NullText = prompt;
            editor.Properties.ShowHeader = false;
            editor.Properties.ShowFooter = false;
            editor.Properties.DropDownRows = Math.Min(10, Math.Max(3, data.Count));
            editor.Properties.Columns.Add(new LookUpColumnInfo(display));
            if (secondColumn != null) editor.Properties.Columns.Add(new LookUpColumnInfo(secondColumn));
            return editor;
        }

        protected static string TextOrNull(Control editor)
        {
            return string.IsNullOrWhiteSpace(editor.Text) ? null : editor.Text.Trim();
        }
    }
}
