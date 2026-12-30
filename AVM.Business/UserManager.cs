using System;
using System.Collections.Generic;
using System.Linq;
using AVM.Core.Entities;
using AVM.DataAccess;

namespace AVM.Business
{
    /// <summary>
    /// Kullanıcı hesapları: ekleme, güncelleme ve şifre işlemleri.
    /// </summary>
    public class UserManager
    {
        public const int AdminRole = 1;
        public const int PersonnelRole = 2;
        public const int StoreRole = 3;
        public const int MinPasswordLength = 6;

        public static string GetRoleName(int roleId)
        {
            return roleId == AdminRole ? "Yönetici" : roleId == PersonnelRole ? "Personel" : "Mağaza Müdürü";
        }

        public object GetUserList()
        {
            using (var uow = new UnitOfWork())
            {
                var stores = uow.Stores.GetAll().ToDictionary(s => s.StoreId, s => s.StoreName);
                var employees = uow.Employees.GetAll().Where(e => e.UserId != null).ToList();

                return uow.Users.GetAll().OrderBy(u => u.RoleId).ThenBy(u => u.FullName).ToList().Select(u => new
                {
                    u.UserId,
                    u.FullName,
                    u.Username,
                    RoleName = GetRoleName(u.RoleId),
                    LinkedTo = GetLink(u, stores, employees),
                    u.Phone,
                    u.Email,
                    u.IsActive
                }).ToList();
            }
        }

        private static string GetLink(User user, Dictionary<int, string> stores, List<Employee> employees)
        {
            if (user.RoleId == StoreRole)
                return user.StoreId.HasValue && stores.ContainsKey(user.StoreId.Value) ? stores[user.StoreId.Value] : "-";
            var employee = employees.FirstOrDefault(e => e.UserId == user.UserId);
            return employee != null ? employee.FullName + " (" + employee.Position + ")" : "-";
        }

        public User GetUser(int userId)
        {
            using (var uow = new UnitOfWork()) return uow.Users.Get(userId);
        }

        /// <summary>
        /// Kullanıcıyı ekler veya (UserId doluysa) günceller. Yeni kullanıcıda şifre zorunludur,
        /// güncellemede boş bırakılırsa eski şifre korunur.
        /// </summary>
        public void SaveUser(User input, string password, int? employeeId)
        {
            var username = (input.Username ?? "").Trim();
            if (username == "") throw new Exception("Kullanıcı adı zorunludur.");
            if (string.IsNullOrWhiteSpace(input.FullName)) throw new Exception("Ad Soyad zorunludur.");
            if (input.RoleId == StoreRole && input.StoreId == null) throw new Exception("Mağaza müdürü için mağaza seçiniz.");
            if (input.RoleId == PersonnelRole && employeeId == null) throw new Exception("Personel hesabı için personel kaydı seçiniz.");
            if (input.UserId == 0 || !string.IsNullOrEmpty(password)) CheckPassword(password);

            using (var uow = new UnitOfWork())
            {
                if (uow.Users.GetAll().Any(u => u.Username == username && u.UserId != input.UserId))
                    throw new Exception("Bu kullanıcı adı zaten kullanılıyor.");

                bool isActiveAdmin = input.RoleId == AdminRole && input.IsActive;
                if (input.UserId != 0 && !isActiveAdmin &&
                    !uow.Users.GetAll().Any(u => u.UserId != input.UserId && u.RoleId == AdminRole && u.IsActive))
                    throw new Exception("Sistemde en az bir aktif yönetici kalmalıdır.");

                var employee = input.RoleId == PersonnelRole ? uow.Employees.Get(employeeId.Value) : null;
                if (employee != null && employee.UserId != null && employee.UserId != input.UserId)
                    throw new Exception("Bu personelin zaten bir kullanıcı hesabı var.");

                var user = input.UserId == 0 ? new User { CreatedAt = DateTime.Now } : uow.Users.Get(input.UserId);
                user.Username = username;
                user.FullName = input.FullName.Trim();
                user.RoleId = input.RoleId;
                user.StoreId = input.RoleId == StoreRole ? input.StoreId : null;
                user.Email = input.Email;
                user.Phone = input.Phone;
                user.IsActive = input.IsActive;
                if (!string.IsNullOrEmpty(password)) user.PasswordHash = PasswordHasher.Hash(password);

                using (var transaction = uow.BeginTransaction())
                {
                    if (input.UserId == 0) uow.Users.Add(user);
                    uow.Save();

                    int userId = user.UserId;
                    foreach (var linked in uow.Employees.GetAll().Where(e => e.UserId == userId).ToList()) linked.UserId = null;
                    if (employee != null) employee.UserId = userId;
                    uow.Save();
                    transaction.Commit();
                }
            }
        }

        public void ChangePassword(int userId, string currentPassword, string newPassword)
        {
            CheckPassword(newPassword);
            using (var uow = new UnitOfWork())
            {
                var user = uow.Users.Get(userId);
                if (user == null) throw new Exception("Kullanıcı bulunamadı.");
                if (!PasswordHasher.Verify(currentPassword, user.PasswordHash)) throw new Exception("Mevcut şifre hatalı.");
                user.PasswordHash = PasswordHasher.Hash(newPassword);
                uow.Save();
            }
        }

        private static void CheckPassword(string password)
        {
            if (string.IsNullOrWhiteSpace(password) || password.Length < MinPasswordLength)
                throw new Exception($"Şifre en az {MinPasswordLength} karakter olmalıdır.");
        }
    }
}
