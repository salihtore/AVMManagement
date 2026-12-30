using System.Linq;
using AVM.Core.Entities;
using AVM.DataAccess;

namespace AVM.Business
{
    public class AuthManager
    {
        /// <summary>
        /// Kullanıcı adı ve şifre doğruysa ve hesap aktifse kullanıcıyı, aksi halde null döndürür.
        /// </summary>
        public User Login(string username, string password)
        {
            using (var uow = new UnitOfWork())
            {
                var user = uow.Users.GetAll().FirstOrDefault(u => u.Username == username);
                if (user == null || !user.IsActive) return null;
                return PasswordHasher.Verify(password, user.PasswordHash) ? user : null;
            }
        }
    }
}
