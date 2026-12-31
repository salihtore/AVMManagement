using System;
using System.Drawing;
using DevExpress.Drawing.Printing;
using DevExpress.XtraGrid.Views.Grid;
using DevExpress.XtraPrinting;

namespace AVM.UI
{
    /// <summary>Listeleri başlıklı, tarihli ve sayfa numaralı PDF raporuna dönüştürür.</summary>
    internal static class PdfReport
    {
        public static void Save(GridView view, string title, string path)
        {
            view.OptionsPrint.AutoWidth = true;
            view.OptionsPrint.UsePrintStyles = true;
            view.AppearancePrint.HeaderPanel.BackColor = Theme.Sidebar;
            view.AppearancePrint.HeaderPanel.ForeColor = Color.White;
            view.AppearancePrint.HeaderPanel.Font = Theme.Font(8.25f, FontStyle.Bold);
            view.AppearancePrint.Row.Font = Theme.Font(8.25f);
            view.AppearancePrint.Lines.BackColor = Theme.Border;

            using (var system = new PrintingSystem())
            using (var link = new PrintableComponentLink(system) { Component = view.GridControl })
            {
                link.PaperKind = DXPaperKind.A4;
                link.Landscape = true;
                link.Margins = new System.Drawing.Printing.Margins(50, 50, 50, 60);
                link.CreateReportHeaderArea += (s, e) => DrawHeader(e.Graph, title, view.DataRowCount);
                var footer = new PageFooterArea();
                footer.Content.AddRange(new[] { "AVM Yönetim Sistemi", "", "Sayfa [Page #]" });
                footer.Font = Theme.Font(8);
                link.PageHeaderFooter = new PageHeaderFooter(null, footer);
                link.CreateDocument();
                link.ExportToPdf(path);
            }
        }

        private static void DrawHeader(BrickGraphics graph, string title, int count)
        {
            float width = graph.ClientPageSize.Width;
            graph.BackColor = Color.Transparent;
            graph.StringFormat = new BrickStringFormat(StringAlignment.Near, StringAlignment.Center);
            graph.Font = Theme.Font(16, FontStyle.Bold);
            graph.DrawString(title, Theme.Text, new RectangleF(0, 0, width, 34), BorderSide.None);
            graph.Font = Theme.Font(9);
            graph.DrawString($"Oluşturma: {DateTime.Now:dd.MM.yyyy HH:mm}   Kayıt sayısı: {count}", Theme.Muted, new RectangleF(0, 34, width, 28), BorderSide.None);
        }
    }
}
