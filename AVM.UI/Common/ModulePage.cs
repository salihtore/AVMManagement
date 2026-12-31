using System;
using System.Drawing;
using System.IO;
using System.Windows.Forms;
using DevExpress.XtraEditors;
using DevExpress.XtraGrid;
using DevExpress.XtraGrid.Views.Grid;

namespace AVM.UI
{
    /// <summary>
    /// Panellerde açılan sayfaların tabanı: üstte arama ve işlem düğmeleri, altta içerik.
    /// </summary>
    public class ModulePage : XtraUserControl
    {
        private readonly FlowLayoutPanel _actions;
        private readonly Panel _toolbar;

        /// <summary>Sayfanın içerik alanı.</summary>
        protected Panel Body { get; }

        public ModulePage()
        {
            Dock = DockStyle.Fill;
            Appearance.BackColor = Theme.Background;
            Appearance.Options.UseBackColor = true;
            Padding = new Padding(Theme.Px(24), Theme.Px(18), Theme.Px(24), Theme.Px(24));

            Body = new Panel { Dock = DockStyle.Fill, BackColor = Theme.Background };
            _toolbar = new Panel { Dock = DockStyle.Top, Height = Theme.Px(52), BackColor = Theme.Background, Visible = false };
            _actions = new FlowLayoutPanel
            {
                Dock = DockStyle.Right, FlowDirection = FlowDirection.RightToLeft, WrapContents = false,
                AutoSize = true, AutoSizeMode = AutoSizeMode.GrowAndShrink, BackColor = Theme.Background
            };
            _toolbar.Controls.Add(_actions);
            Controls.Add(Body);
            Controls.Add(_toolbar);
        }

        /// <summary>Verileri yükler; sayfa açılınca ve her işlemden sonra çağrılır.</summary>
        protected virtual void LoadData() { }

        protected override void OnLoad(EventArgs e)
        {
            base.OnLoad(e);
            Msg.Try(LoadData);
        }

        /// <summary>İşlemi çalıştırır, başarılıysa listeyi ve menü rozetlerini yeniler.</summary>
        protected void Run(Action action)
        {
            if (Msg.Try(action)) Reload();
        }

        /// <summary>Pencereyi açar, kaydedildiyse listeyi yeniler.</summary>
        protected void Edit(Func<XtraForm> create)
        {
            Msg.Try(() =>
            {
                using (var form = create())
                    if (form.ShowDialog(FindForm()) == DialogResult.OK) Reload();
            });
        }

        private void Reload()
        {
            Msg.Try(LoadData);
            Shell?.RefreshBadges();
        }

        protected ShellForm Shell { get { return FindForm() as ShellForm; } }

        /// <summary>
        /// Araç çubuğuna düğme ekler. İlk eklenen en sağda durur; ana işlem dolu renkte çizilir.
        /// </summary>
        protected SimpleButton AddAction(string text, string icon, Action onClick, bool primary = false, Color? iconColor = null)
        {
            var button = CreateButton(text, icon, primary, iconColor);
            button.Margin = new Padding(Theme.Px(8), 0, 0, 0);
            button.Click += (s, e) => onClick();
            _actions.Controls.Add(button);
            _toolbar.Visible = true;
            return button;
        }

        internal static SimpleButton CreateButton(string text, string icon, bool primary, Color? iconColor = null)
        {
            var button = new SimpleButton { Text = text, Height = Theme.Px(38), Cursor = Cursors.Hand };
            button.Appearance.Font = Theme.Font(9.75f, FontStyle.Bold);
            button.Appearance.Options.UseFont = true;
            if (primary)
            {
                button.Appearance.BackColor = Theme.Primary;
                button.Appearance.ForeColor = Color.White;
                button.Appearance.Options.UseBackColor = button.Appearance.Options.UseForeColor = true;
            }
            if (icon != null)
            {
                button.ImageOptions.Image = Theme.Glyph(icon, 16, primary ? Color.White : iconColor ?? Theme.Primary);
                button.ImageOptions.ImageToTextAlignment = ImageAlignToText.LeftCenter;
                button.ImageOptions.ImageToTextIndent = Theme.Px(6);
            }
            button.Width = TextRenderer.MeasureText(text, button.Appearance.Font).Width + Theme.Px(icon == null ? 36 : 56);
            return button;
        }

        protected void AddSearch(GridControl grid, string prompt)
        {
            var search = new SearchControl { Client = grid, Width = Theme.Px(300), Location = new Point(0, Theme.Px(3)) };
            search.Properties.NullValuePrompt = prompt;
            search.Properties.ShowNullValuePrompt = ShowNullValuePromptOptions.EmptyValue | ShowNullValuePromptOptions.EditorFocused;
            _toolbar.Controls.Add(search);
            _toolbar.Visible = true;
        }

        /// <summary>Ortak görünümde bir tablo oluşturur ve verilen kutuya yerleştirir.</summary>
        protected static GridControl CreateGrid(Control parent, out GridView view)
        {
            var grid = new GridControl { Dock = DockStyle.Fill };
            view = new GridView(grid);
            grid.MainView = view;
            GridHelper.ApplyStyle(view);
            parent.Controls.Add(grid);
            return grid;
        }

        /// <summary>İçerik alanının tamamını kaplayan tablo.</summary>
        protected GridControl CreateGrid(out GridView view)
        {
            var card = new CardPanel { Dock = DockStyle.Fill };
            Body.Controls.Add(card);
            return CreateGrid(card, out view);
        }

        /// <summary>Araç çubuğuna listenin Excel ve PDF çıktısı düğmelerini ekler.</summary>
        protected void AddExport(GridView view, string name)
        {
            AddAction("Excel", Icons.Export, () => Export(name, "Excel dosyası|*.xlsx", path => view.ExportToXlsx(path)), iconColor: Theme.Success);
            AddAction("PDF", Icons.Document, () => Export(name, "PDF dosyası|*.pdf", path => PdfReport.Save(view, name, path)), iconColor: Theme.Danger);
        }

        private void Export(string name, string filter, Action<string> save)
        {
            using (var dialog = new SaveFileDialog { Filter = filter, FileName = $"{name} {DateTime.Today:yyyy-MM-dd}" })
            {
                if (dialog.ShowDialog(FindForm()) != DialogResult.OK) return;
                if (Msg.Try(() => save(dialog.FileName)) && Msg.Confirm(Path.GetFileName(dialog.FileName) + " kaydedildi. Açılsın mı?", "Dışa Aktar"))
                    Msg.Try(() => System.Diagnostics.Process.Start(dialog.FileName));
            }
        }

        /// <summary>Eşit genişlikte gösterge kartları satırı.</summary>
        internal static TableLayoutPanel CreateCardRow(params Control[] cards)
        {
            var row = CreateColumns(cards);
            row.Dock = DockStyle.Top;
            row.Height = Theme.Px(124);
            return row;
        }

        /// <summary>Kontrolleri aralarında boşlukla yan yana dizer.</summary>
        internal static TableLayoutPanel CreateColumns(params Control[] controls)
        {
            var table = new TableLayoutPanel { Dock = DockStyle.Fill, RowCount = 1, ColumnCount = controls.Length, BackColor = Theme.Background };
            table.RowStyles.Add(new RowStyle(SizeType.Percent, 100));
            for (int i = 0; i < controls.Length; i++)
            {
                table.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100f / controls.Length));
                controls[i].Dock = DockStyle.Fill;
                controls[i].Margin = new Padding(i == 0 ? 0 : Theme.Px(8), 0, i == controls.Length - 1 ? 0 : Theme.Px(8), Theme.Px(16));
                table.Controls.Add(controls[i], i, 0);
            }
            return table;
        }
    }
}
