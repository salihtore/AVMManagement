using System;
using System.Collections.Generic;
using System.Linq;
using AVM.Core.Entities;
using AVM.DataAccess;

namespace AVM.Business
{
    public class ShiftManager
    {
        private readonly UnitOfWork _uow;

        public ShiftManager()
        {
            _uow = new UnitOfWork();
        }

        public List<Shift> GetShiftsByEmployee(int employeeId)
        {
            return _uow.Shifts.GetAll()
                       .Where(s => s.EmployeeId == employeeId && s.StartTime >= DateTime.Today)
                       .OrderBy(s => s.StartTime)
                       .ToList();
        }

        public object GetUpcomingShifts()
        {
            return (from s in _uow.Shifts.GetAll()
                    join e in _uow.Employees.GetAll() on s.EmployeeId equals e.EmployeeId
                    where s.EndTime >= DateTime.Today
                    orderby s.StartTime, e.FullName
                    select new { s.ShiftId, EmployeeName = e.FullName, e.Position, s.StartTime, s.EndTime, s.Location, s.Note })
                   .ToList();
        }

        public void AddShift(int employeeId, DateTime start, DateTime end, string location, string note)
        {
            if (end <= start) throw new Exception("Vardiya bitişi başlangıcından sonra olmalıdır.");
            if ((end - start).TotalHours > 24) throw new Exception("Vardiya 24 saatten uzun olamaz.");

            if (_uow.Shifts.GetAll().Any(s => s.EmployeeId == employeeId && s.StartTime < end && s.EndTime > start))
                throw new Exception("Personelin bu saatlerde başka bir vardiyası var.");

            var firstDay = start.Date;
            var lastDay = end.Date;
            if (_uow.LeaveRequests.GetAll().Any(l => l.EmployeeId == employeeId && l.Status == "Approved"
                                                     && l.StartDate <= lastDay && l.EndDate >= firstDay))
                throw new Exception("Personel bu tarihte izinli.");

            _uow.Shifts.Add(new Shift { EmployeeId = employeeId, StartTime = start, EndTime = end, Location = location, Note = note });
            _uow.Save();
        }

        public void DeleteShift(int shiftId)
        {
            _uow.Shifts.Delete(shiftId);
            _uow.Save();
        }
    }
}
