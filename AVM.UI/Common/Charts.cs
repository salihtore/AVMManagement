using System.Collections.Generic;
using System.Drawing;
using System.Windows.Forms;
using DevExpress.Utils;
using DevExpress.XtraCharts;

namespace AVM.UI
{
    /// <summary>Ortak görünümde grafikler.</summary>
    internal static class Charts
    {
        // Grafik önce ekrana yerleştirilir: DevExpress, eksenleri taşıyan Diagram nesnesini ancak kontrol oluşunca kurar.
        private static ChartControl Create(Control parent, bool legend)
        {
            while (parent.Controls.Count > 0) parent.Controls[0].Dispose();
            var chart = new ChartControl { Dock = DockStyle.Fill, BackColor = Theme.Surface };
            chart.BorderOptions.Visibility = DefaultBoolean.False;
            chart.Legend.Visibility = legend ? DefaultBoolean.True : DefaultBoolean.False;
            chart.Legend.Border.Visibility = DefaultBoolean.False;
            chart.Legend.AlignmentHorizontal = LegendAlignmentHorizontal.Center;
            chart.Legend.AlignmentVertical = LegendAlignmentVertical.BottomOutside;
            chart.Legend.Direction = LegendDirection.LeftToRight;
            chart.Legend.Font = Theme.Font(9);
            chart.Legend.TextColor = Theme.Muted;
            parent.Controls.Add(chart);
            chart.CreateControl();
            return chart;
        }

        /// <summary>Her serisi kategori başına bir çubuk olan grafik.</summary>
        public static ChartControl Bars(Control parent, bool legend)
        {
            return Create(parent, legend);
        }

        public static void AddBars(ChartControl chart, string name, Color color, IEnumerable<KeyValuePair<string, decimal>> values, bool rotated = false)
        {
            var series = new Series(name, ViewType.Bar) { ArgumentScaleType = ScaleType.Qualitative, CrosshairLabelPattern = "{S}: {V:c0}" };
            var view = (BarSeriesView)series.View;
            view.Color = color;
            view.FillStyle.FillMode = FillMode.Solid;
            view.Border.Visibility = DefaultBoolean.False;
            view.BarWidth = 0.6;
            series.LabelsVisibility = DefaultBoolean.False;
            foreach (var value in values) series.Points.Add(new SeriesPoint(value.Key, (double)value.Value));
            chart.Series.Add(series);

            var diagram = chart.Diagram as XYDiagram;
            if (diagram == null) return;
            diagram.Rotated = rotated;
            diagram.DefaultPane.BorderVisible = false;
            diagram.DefaultPane.BackColor = Theme.Surface;
            diagram.AxisY.Label.TextPattern = "{V:#,0,} bin ₺";
            diagram.AxisY.GridLines.Color = Theme.Border;
            diagram.AxisY.Interlaced = false;
            foreach (var axis in new Axis2D[] { diagram.AxisX, diagram.AxisY })
            {
                axis.Label.Font = Theme.Font(8.25f);
                axis.Label.TextColor = Theme.Muted;
                axis.Tickmarks.Visible = axis.Tickmarks.MinorVisible = false;
                axis.Color = Theme.Border;
            }
        }

        public static ChartControl Doughnut(Control parent, string centerText, params KeyValuePair<string, int>[] values)
        {
            var chart = Create(parent, true);
            var series = new Series("", ViewType.Doughnut) { LegendTextPattern = "{A}: {V}", CrosshairLabelPattern = "{A}: {V}", ToolTipPointPattern = "{A}: {V}" };
            series.LabelsVisibility = DefaultBoolean.False;
            var view = (DoughnutSeriesView)series.View;
            view.HoleRadiusPercent = 68;
            view.TotalLabel.Visible = true;
            view.TotalLabel.TextPattern = centerText;
            view.TotalLabel.Font = Theme.Font(16, FontStyle.Bold);
            view.TotalLabel.TextColor = Theme.Text;
            var colors = new[] { Theme.Primary, Color.FromArgb(203, 213, 225) };
            for (int i = 0; i < values.Length; i++)
                series.Points.Add(new SeriesPoint(values[i].Key, values[i].Value) { Color = colors[i % colors.Length] });
            chart.Series.Add(series);
            return chart;
        }
    }
}
