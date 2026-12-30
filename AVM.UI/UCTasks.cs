using AVM.Business;
using AVM.Core.Entities;
using DevExpress.XtraGrid;
using DevExpress.XtraGrid.Views.Grid;

namespace AVM.UI
{
    /// <summary>Personele atanan görevler.</summary>
    public class UCTasks : ModulePage
    {
        private readonly int _employeeId;
        private readonly GridControl grid;
        private readonly GridView view;

        public UCTasks(int employeeId)
        {
            _employeeId = employeeId;
            grid = CreateGrid(out view);
            AddAction("Görevi Tamamla", Icons.Check, Complete, true);
        }

        protected override void LoadData()
        {
            GridHelper.Bind(grid, new TaskManager().GetTasksByEmployee(_employeeId));
        }

        private void Complete()
        {
            var task = view.GetFocusedRow() as EmployeeTask;
            if (task == null) Msg.Warn("Lütfen listeden bir görev seçiniz.");
            else if (task.IsCompleted) Msg.Info("Bu görev zaten tamamlanmış.");
            else if (Msg.Confirm($"\"{task.Title}\" görevini tamamladınız mı?")) Run(() => new TaskManager().CompleteTask(task.TaskId));
        }
    }
}
