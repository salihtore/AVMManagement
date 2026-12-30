using System;
using AVM.Business;
using DevExpress.XtraGrid;
using DevExpress.XtraGrid.Views.Grid;

namespace AVM.UI
{
    /// <summary>Yöneticinin AVM personeline vardiya ve görev atadığı ekran.</summary>
    public class UCAdminAssignments : ModulePage
    {
        private readonly GridControl gridShifts, gridTasks;
        private readonly GridView viewShifts, viewTasks;

        public UCAdminAssignments()
        {
            var shifts = new CardPanel("Yaklaşan Vardiyalar");
            var tasks = new CardPanel("Görevler");
            gridShifts = CreateGrid(shifts, out viewShifts);
            gridTasks = CreateGrid(tasks, out viewTasks);
            Body.Controls.Add(CreateColumns(shifts, tasks));

            AddAction("Vardiya Ekle", Icons.Calendar, () => Edit(() => new ShiftForm()), true);
            AddAction("Görev Ata", Icons.Task, () => Edit(() => new TaskForm()), true);
            AddAction("Görevi Sil", Icons.Delete, () => Delete(viewTasks, "TaskId", "Seçili görev silinsin mi?", id => new TaskManager().DeleteTask(id)), iconColor: Theme.Danger);
            AddAction("Vardiyayı Sil", Icons.Delete, () => Delete(viewShifts, "ShiftId", "Seçili vardiya silinsin mi?", id => new ShiftManager().DeleteShift(id)), iconColor: Theme.Danger);
        }

        protected override void LoadData()
        {
            GridHelper.Bind(gridShifts, new ShiftManager().GetUpcomingShifts(), "Position", "Note");
            GridHelper.Bind(gridTasks, new TaskManager().GetAllTasks(), "Position", "Description", "CompletedAt");
        }

        private void Delete(GridView view, string field, string question, Action<int> delete)
        {
            int id;
            if (GridHelper.TryGetSelected(view, field, out id) && Msg.Confirm(question)) Run(() => delete(id));
        }
    }
}
