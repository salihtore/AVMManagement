using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Windows.Forms;
using DevExpress.Utils;
using DevExpress.XtraGrid;
using DevExpress.XtraGrid.Columns;
using DevExpress.XtraGrid.Views.Base;
using DevExpress.XtraGrid.Views.Grid;

namespace AVM.UI
{
    /// <summary>
    /// Tabloların ortak davranışı: veri bağlama, Türkçe başlıklar, para/tarih biçimi, durum etiketleri
    /// ve gizli kimlik sütunları.
    /// </summary>
    internal static class GridHelper
    {
        private static readonly Dictionary<string, string> Captions = new Dictionary<string, string>
        {
            { "FullName", "Ad Soyad" }, { "EmployeeName", "Personel" }, { "Position", "Pozisyon" }, { "Salary", "Maaş" },
            { "Phone", "Telefon" }, { "Email", "E-Posta" }, { "Status", "Durum" }, { "StartDate", "Başlangıç" },
            { "EndDate", "Bitiş" }, { "ShiftStart", "Mesai Başı" }, { "ShiftEnd", "Mesai Sonu" },
            { "CompanyName", "Firma Adı" }, { "StoreName", "Mağaza" }, { "TenantName", "Kiracı" }, { "ContactName", "Yetkili" },
            { "ContractEnd", "Sözleşme Bitişi" }, { "MonthlyRent", "Aylık Kira" }, { "TurnoverRate", "Ciro Payı" },
            { "Period", "Dönem" }, { "DueDate", "Vade" }, { "Amount", "Tutar" }, { "LateFee", "Gecikme Bedeli" }, { "PaidAmount", "Ödenen" },
            { "RemainingAmount", "Kalan" }, { "PaidStatus", "Durum" }, { "PaidDate", "Ödeme Tarihi" },
            { "Category", "Kategori" }, { "Date", "Tarih" }, { "Description", "Açıklama" },
            { "LeaveType", "İzin Türü" }, { "Reason", "Sebep" }, { "RejectionReason", "Red Sebebi" },
            { "RequestType", "Talep Türü" }, { "CreatedAt", "Oluşturulma" }, { "ResolvedAt", "Çözülme" },
            { "StartTime", "Başlangıç" }, { "EndTime", "Bitiş" }, { "Location", "Konum" }, { "Note", "Not" },
            { "Title", "Başlık" }, { "Content", "İçerik" }, { "IsCompleted", "Durum" }, { "AssignedAt", "Atanma" },
            { "CompletedAt", "Tamamlanma" }, { "CreatedDate", "Yayın Tarihi" }, { "SentDate", "Gönderim" },
            { "IsRead", "Durum" }, { "SenderName", "Gönderen" }, { "ReceiverName", "Alıcı" },
            { "Username", "Kullanıcı Adı" }, { "RoleName", "Rol" }, { "LinkedTo", "Bağlı Kayıt" }, { "IsActive", "Durum" }
        };

        private static readonly Dictionary<string, string> StatusTexts = new Dictionary<string, string>
        {
            { "Pending", "Beklemede" }, { "Approved", "Onaylandı" }, { "Rejected", "Reddedildi" },
            { "Resolved", "Çözüldü" }, { "Active", "Aktif" }, { "Inactive", "Pasif" }
        };

        private static readonly Dictionary<string, Color> StatusColors = new Dictionary<string, Color>
        {
            { "Beklemede", Theme.Warning }, { "Kısmi Ödendi", Theme.Warning }, { "Bekleniyor", Theme.Warning }, { "Devam Ediyor", Theme.Warning },
            { "Reddedildi", Theme.Danger }, { "Ödenmedi", Theme.Danger }, { "Gecikmiş", Theme.Danger },
            { "Onaylandı", Theme.Success }, { "Çözüldü", Theme.Success }, { "Aktif", Theme.Success }, { "Tamamlandı", Theme.Success },
            { "Yeni", Theme.Primary }
        };

        private static readonly HashSet<string> StatusColumns = new HashSet<string> { "Status", "PaidStatus", "IsCompleted", "IsRead", "IsActive" };
        private static readonly HashSet<string> TimeColumns = new HashSet<string> { "StartTime", "EndTime", "SentDate" };

        public static void Bind(GridControl grid, object data, params string[] hiddenColumns)
        {
            var view = (GridView)grid.MainView;
            int focused = view.FocusedRowHandle;

            grid.DataSource = data;
            grid.ForceInitialize();
            view.PopulateColumns();

            foreach (GridColumn column in view.Columns)
            {
                string caption;
                if (Captions.TryGetValue(column.FieldName, out caption)) column.Caption = caption;

                if (column.FieldName.EndsWith("Id") || Array.IndexOf(hiddenColumns, column.FieldName) >= 0)
                    column.Visible = false;

                if (StatusColumns.Contains(column.FieldName))
                {
                    column.AppearanceCell.TextOptions.HAlignment = HorzAlignment.Center;
                    column.AppearanceHeader.TextOptions.HAlignment = HorzAlignment.Center;
                    if (column.ColumnType == typeof(bool)) column.ColumnEdit = new DevExpress.XtraEditors.Repository.RepositoryItemTextEdit();
                }

                var type = Nullable.GetUnderlyingType(column.ColumnType) ?? column.ColumnType;
                if (type == typeof(decimal))
                {
                    SetFormat(column, FormatType.Numeric, "c2");
                    column.AppearanceHeader.TextOptions.HAlignment = HorzAlignment.Far;
                }
                else if (column.FieldName == "Period") SetFormat(column, FormatType.DateTime, "MMMM yyyy");
                else if (type == typeof(DateTime))
                    SetFormat(column, FormatType.DateTime, TimeColumns.Contains(column.FieldName) ? "dd.MM.yyyy HH:mm" : "dd.MM.yyyy");
            }

            // Para, tarih ve durum sütunları kısalmaz; yer daralınca yalnızca metin sütunları kısalır.
            foreach (GridColumn column in view.Columns)
                if (column.Visible && (column.DisplayFormat.FormatType != FormatType.None || StatusColumns.Contains(column.FieldName)))
                    column.MinWidth = column.GetBestWidth();
            view.BestFitColumns();
            if (focused >= 0 && focused < view.DataRowCount) view.FocusedRowHandle = focused;
        }

        /// <summary>Seçili satırın alanını döndürür; satır seçili değilse kullanıcıyı uyarır.</summary>
        public static bool TryGetSelected<T>(ColumnView view, string field, out T value)
        {
            value = default(T);
            if (view.FocusedRowHandle < 0 || view.GetFocusedRow() == null)
            {
                Msg.Warn("Lütfen listeden bir kayıt seçiniz.");
                return false;
            }
            var row = view.GetFocusedRow();
            value = (T)row.GetType().GetProperty(field).GetValue(row, null);
            return true;
        }

        public static void ApplyStyle(GridView view)
        {
            view.OptionsBehavior.Editable = false;
            view.OptionsView.ShowGroupPanel = false;
            view.OptionsView.ShowIndicator = false;
            view.OptionsView.ShowVerticalLines = DefaultBoolean.False;
            view.OptionsView.EnableAppearanceEvenRow = false;
            view.OptionsSelection.EnableAppearanceFocusedCell = false;
            view.OptionsFind.AllowFindPanel = false;
            view.FocusRectStyle = DrawFocusRectStyle.None;
            view.BorderStyle = DevExpress.XtraEditors.Controls.BorderStyles.NoBorder;
            view.RowHeight = 34;
            view.ColumnPanelRowHeight = 36;
            view.Appearance.HeaderPanel.Font = Theme.Font(9, FontStyle.Bold);
            view.Appearance.HeaderPanel.ForeColor = Theme.Muted;
            view.Appearance.HeaderPanel.Options.UseFont = view.Appearance.HeaderPanel.Options.UseForeColor = true;
            view.Appearance.Row.ForeColor = Theme.Text;
            view.Appearance.Row.Options.UseForeColor = true;
            view.Appearance.HorzLine.BackColor = Theme.Border;
            view.Appearance.HorzLine.Options.UseBackColor = true;
            foreach (var row in new[] { view.Appearance.FocusedRow, view.Appearance.HideSelectionRow, view.Appearance.SelectedRow })
            {
                row.BackColor = Theme.Tint(Theme.Primary, 10);
                row.ForeColor = Theme.Text;
                row.Options.UseBackColor = row.Options.UseForeColor = true;
            }

            view.CustomColumnDisplayText += TranslateStatus;
            view.CustomDrawCell += DrawStatus;
            view.CustomDrawEmptyForeground += DrawEmpty;
        }

        private static void SetFormat(GridColumn column, FormatType type, string format)
        {
            column.DisplayFormat.FormatType = type;
            column.DisplayFormat.FormatString = format;
        }

        private static void TranslateStatus(object sender, CustomColumnDisplayTextEventArgs e)
        {
            string text;
            if (e.Value is string && e.Column.FieldName == "Status" && StatusTexts.TryGetValue((string)e.Value, out text)) e.DisplayText = text;
            else if (e.Value is bool)
            {
                bool value = (bool)e.Value;
                if (e.Column.FieldName == "IsCompleted") e.DisplayText = value ? "Tamamlandı" : "Devam Ediyor";
                else if (e.Column.FieldName == "IsRead") e.DisplayText = value ? "Okundu" : "Yeni";
                else if (e.Column.FieldName == "IsActive") e.DisplayText = value ? "Aktif" : "Pasif";
            }
        }

        // Durum sütunlarını renkli, yuvarlak köşeli etiket olarak çizer.
        private static void DrawStatus(object sender, RowCellCustomDrawEventArgs e)
        {
            if (!StatusColumns.Contains(e.Column.FieldName) || string.IsNullOrEmpty(e.DisplayText)) return;

            Color color;
            if (!StatusColors.TryGetValue(e.DisplayText, out color)) color = Theme.Muted;

            e.Appearance.FillRectangle(e.Cache, e.Bounds);
            var font = Theme.Font(8.25f, FontStyle.Bold);
            var g = e.Cache.Graphics;
            var size = TextRenderer.MeasureText(e.DisplayText, font);
            int width = Math.Min(size.Width + Theme.Px(14), e.Bounds.Width - Theme.Px(4)), height = Theme.Px(22);
            var pill = new Rectangle(e.Bounds.X + (e.Bounds.Width - width) / 2, e.Bounds.Y + (e.Bounds.Height - height) / 2, width, height);

            var smoothing = g.SmoothingMode;
            g.SmoothingMode = SmoothingMode.AntiAlias;
            using (var path = Theme.RoundedRect(pill, height / 2))
            using (var brush = new SolidBrush(Theme.Tint(color, 14))) g.FillPath(brush, path);
            g.SmoothingMode = smoothing;
            TextRenderer.DrawText(g, e.DisplayText, font, pill, color, TextFormatFlags.HorizontalCenter | TextFormatFlags.VerticalCenter | TextFormatFlags.NoPadding | TextFormatFlags.EndEllipsis);
            e.Handled = true;
        }

        private static void DrawEmpty(object sender, CustomDrawEventArgs e)
        {
            if (((GridView)sender).DataRowCount > 0) return;
            TextRenderer.DrawText(e.Cache.Graphics, "Gösterilecek kayıt yok", Theme.Font(10), e.Bounds, Theme.Muted, TextFormatFlags.HorizontalCenter | TextFormatFlags.VerticalCenter);
        }
    }
}
