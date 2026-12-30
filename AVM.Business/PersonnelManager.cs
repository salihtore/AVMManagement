using AVM.Core.Entities;
using AVM.DataAccess;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace AVM.Business
{
    public class PersonnelManager
    {
        private UnitOfWork _uow;

        public PersonnelManager()
        {
            _uow = new UnitOfWork();
        }

        // ============================
        // ADMIN OPERATIONS
        // ============================

        public List<Employee> GetAllEmployees()
        {
            return _uow.Employees.GetAll().ToList();
        }

        /// <summary>
        /// Personel listesi. Mağaza verilirse yalnızca o mağazanın personeli döner.
        /// </summary>
        public object GetEmployeeList(int? storeId = null)
        {
            return (from e in _uow.Employees.GetAll()
                    join s in _uow.Stores.GetAll() on e.StoreId equals (int?)s.StoreId into stores
                    from s in stores.DefaultIfEmpty()
                    where storeId == null || e.StoreId == storeId
                    orderby e.Status, e.FullName
                    select new
                    {
                        e.EmployeeId, e.FullName, e.Position, StoreName = s != null ? s.StoreName : "AVM Yönetimi",
                        e.Phone, e.Salary, e.StartDate, e.ShiftStart, e.ShiftEnd, e.Status
                    }).ToList();
        }

        public Employee GetEmployeeById(int id)
        {
            return _uow.Employees.Get(id);
        }

        public void AddEmployee(string fullName, string position, decimal salary, string phone, string status, DateTime startDate,
            int? storeId = null, string shiftStart = "09:00", string shiftEnd = "18:00")
        {
            if (string.IsNullOrWhiteSpace(fullName)) throw new Exception("Ad Soyad zorunludur.");

            var emp = new Employee
            {
                FullName = fullName,
                Position = position,
                Salary = salary,
                Phone = phone,
                Status = status,
                StartDate = startDate,
                ShiftStart = shiftStart,
                ShiftEnd = shiftEnd,
                WorkedDays = 0,
                StoreId = storeId,
                UserId = null
            };
            _uow.Employees.Add(emp);
            _uow.Save();
        }

        /// <summary>
        /// İzin, vardiya veya görev kaydı olan personel silinmez, pasife alınır.
        /// </summary>
        public DeleteResult DeleteEmployee(int id)
        {
            bool hasHistory =
                _uow.LeaveRequests.GetAll().Any(r => r.EmployeeId == id) ||
                _uow.Shifts.GetAll().Any(r => r.EmployeeId == id) ||
                _uow.Tasks.GetAll().Any(r => r.EmployeeId == id);

            if (hasHistory)
            {
                _uow.Employees.Get(id).Status = "Inactive";
                _uow.Save();
                return DeleteResult.Deactivated;
            }

            _uow.Employees.Delete(id);
            _uow.Save();
            return DeleteResult.Deleted;
        }

        /// <summary>
        /// Mağazaya bağlı olmayan, aktif AVM personeli (güvenlik, temizlik, teknik...).
        /// </summary>
        public List<Employee> GetActiveAvmPersonnel()
        {
            return _uow.Employees.GetAll()
                .Where(e => e.StoreId == null && e.Status == "Active")
                .OrderBy(e => e.FullName)
                .ToList();
        }

        public void UpdateEmployee(int id, string fullName, string position, decimal salary, string phone, int? storeId, string shiftStart, string shiftEnd)
        {
            if (string.IsNullOrWhiteSpace(fullName)) throw new Exception("Ad Soyad zorunludur.");

            var emp = _uow.Employees.Get(id);
            if (emp != null)
            {
                emp.FullName = fullName;
                emp.Position = position;
                emp.Salary = salary;
                emp.Phone = phone;
                emp.StoreId = storeId;
                emp.ShiftStart = shiftStart;
                emp.ShiftEnd = shiftEnd;
                _uow.Employees.Update(emp);
                _uow.Save();
            }
        }

        // ============================
        // PERSONNEL OPERATIONS
        // ============================

        public Employee GetEmployeeByUserId(int userId)
        {
            return _uow.Employees.GetAll().FirstOrDefault(e => e.UserId == userId);
        }

        public void LinkUserToEmployee(int employeeId, int userId)
        {
             var emp = _uow.Employees.Get(employeeId);
             if(emp != null)
             {
                 emp.UserId = userId;
                 _uow.Employees.Update(emp);
                 _uow.Save();
             }
        }

    }
}
