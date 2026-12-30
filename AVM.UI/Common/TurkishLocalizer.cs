using DevExpress.XtraEditors.Controls;
using DevExpress.XtraGrid.Localization;

namespace AVM.UI
{
    /// <summary>
    /// DevExpress bileşenlerinin kullanıcıya görünen metinlerinin Türkçe karşılıkları.
    /// </summary>
    internal class TurkishLocalizer : Localizer
    {
        public static void Activate()
        {
            Active = new TurkishLocalizer();
            GridLocalizer.Active = new TurkishGridLocalizer();
        }

        public override string Language { get { return "Türkçe"; } }

        public override string GetLocalizedString(StringId id)
        {
            switch (id)
            {
                case StringId.XtraMessageBoxOkButtonText: return "Tamam";
                case StringId.XtraMessageBoxCancelButtonText: return "İptal";
                case StringId.XtraMessageBoxYesButtonText: return "Evet";
                case StringId.XtraMessageBoxNoButtonText: return "Hayır";
                case StringId.OK: return "Tamam";
                case StringId.Cancel: return "İptal";
                case StringId.DateEditToday: return "Bugün";
                case StringId.DateEditClear: return "Temizle";
                case StringId.InvalidValueText: return "Geçersiz değer";
                case StringId.LookUpColumnDefaultName: return "Ad";
                case StringId.TextEditMenuCopy: return "Kopyala";
                case StringId.TextEditMenuCut: return "Kes";
                case StringId.TextEditMenuPaste: return "Yapıştır";
                case StringId.TextEditMenuDelete: return "Sil";
                case StringId.TextEditMenuUndo: return "Geri al";
                case StringId.TextEditMenuSelectAll: return "Tümünü seç";
                default: return base.GetLocalizedString(id);
            }
        }

        private class TurkishGridLocalizer : GridLocalizer
        {
            public override string Language { get { return "Türkçe"; } }

            public override string GetLocalizedString(GridStringId id)
            {
                switch (id)
                {
                    case GridStringId.MenuColumnSortAscending: return "Artan sırala";
                    case GridStringId.MenuColumnSortDescending: return "Azalan sırala";
                    case GridStringId.MenuColumnClearSorting: return "Sıralamayı kaldır";
                    case GridStringId.MenuColumnGroup: return "Bu sütuna göre grupla";
                    case GridStringId.MenuColumnUnGroup: return "Gruplamayı kaldır";
                    case GridStringId.MenuColumnRemoveColumn: return "Sütunu gizle";
                    case GridStringId.MenuColumnColumnCustomization: return "Sütun seçici";
                    case GridStringId.MenuColumnBestFit: return "Sütunu sığdır";
                    case GridStringId.MenuColumnBestFitAllColumns: return "Tüm sütunları sığdır";
                    case GridStringId.MenuColumnFilterEditor: return "Filtre düzenleyici...";
                    case GridStringId.MenuColumnFindFilterShow: return "Arama panelini göster";
                    case GridStringId.MenuColumnAutoFilterRowShow: return "Filtre satırını göster";
                    case GridStringId.MenuGroupPanelShow: return "Gruplama panelini göster";
                    case GridStringId.MenuGroupPanelHide: return "Gruplama panelini gizle";
                    case GridStringId.GridGroupPanelText: return "Gruplamak için sütun başlığını buraya sürükleyin";
                    case GridStringId.PopupFilterAll: return "(Tümü)";
                    case GridStringId.FilterPanelCustomizeButton: return "Filtreyi düzenle";
                    default: return base.GetLocalizedString(id);
                }
            }
        }
    }
}
