using System;
using System.Collections.Generic;
using System.Linq;
using AVM.Core.Entities;
using AVM.DataAccess;

namespace AVM.Business
{
    public class TaskManager
    {
        private readonly UnitOfWork _uow;

        public TaskManager()
        {
            _uow = new UnitOfWork();
        }

        public List<EmployeeTask> GetTasksByEmployee(int employeeId)
        {
            return _uow.Tasks.GetAll()
                       .Where(t => t.EmployeeId == employeeId)
                       .OrderBy(t => t.IsCompleted)
                       .ThenByDescending(t => t.AssignedAt)
                       .ToList();
        }

        public object GetAllTasks()
        {
            return (from t in _uow.Tasks.GetAll()
                    join e in _uow.Employees.GetAll() on t.EmployeeId equals e.EmployeeId
                    orderby t.IsCompleted, t.AssignedAt descending
                    select new { t.TaskId, EmployeeName = e.FullName, e.Position, t.Title, t.Description, t.IsCompleted, t.AssignedAt, t.CompletedAt })
                   .ToList();
        }

        public void AddTask(int employeeId, string title, string description)
        {
            if (string.IsNullOrWhiteSpace(title)) throw new Exception("Görev başlığı zorunludur.");

            _uow.Tasks.Add(new EmployeeTask
            {
                EmployeeId = employeeId,
                Title = title.Trim(),
                Description = description,
                IsCompleted = false,
                AssignedAt = DateTime.Now
            });
            _uow.Save();
        }

        public void DeleteTask(int taskId)
        {
            _uow.Tasks.Delete(taskId);
            _uow.Save();
        }

        public void CompleteTask(int taskId)
        {
            var task = _uow.Tasks.Get(taskId);
            if (task != null)
            {
                task.IsCompleted = true;
                task.CompletedAt = DateTime.Now;
                _uow.Tasks.Update(task);
                _uow.Save();
            }
        }
    }
}
