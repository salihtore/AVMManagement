using System.Linq;
using AVM.Business;
using AVM.Core.Entities;
using DevExpress.XtraEditors;

namespace AVM.UI
{
    /// <summary>Kullanıcı hesabı ekleme, düzenleme ve şifre sıfırlama.</summary>
    public class UserForm : DialogForm
    {
        private readonly User _user;
        private readonly TextEdit txtFullName, txtUsername, txtPassword, txtPhone, txtEmail;
        private readonly ComboBoxEdit cmbRole;
        private readonly LookUpEdit cmbStore, cmbEmployee;
        private readonly CheckEdit chkActive;

        public UserForm(int? userId)
            : base(userId.HasValue ? "Kullanıcıyı Düzenle" : "Yeni Kullanıcı", "Hesap, rol ve bağlı olduğu kayıt", Icons.Users)
        {
            _user = userId.HasValue ? new UserManager().GetUser(userId.Value) : new User { RoleId = UserManager.StoreRole, IsActive = true };
            var employees = new PersonnelManager().GetActiveAvmPersonnel().Where(e => e.UserId == null || e.UserId == _user.UserId).ToList();

            txtFullName = AddRow("Ad soyad", new TextEdit { Text = _user.FullName });
            txtUsername = AddRow("Kullanıcı adı", new TextEdit { Text = _user.Username });
            txtPassword = AddRow(userId.HasValue ? "Yeni şifre" : "Şifre", new TextEdit());
            txtPassword.Properties.UseSystemPasswordChar = true;
            if (userId.HasValue) AddNote("Boş bırakırsanız mevcut şifre değişmez.");

            cmbRole = AddRow("Rol", Choice(new[] { 1, 2, 3 }.Select(UserManager.GetRoleName).ToArray()));
            cmbStore = AddRow("Mağaza", LookUp(new StoreManager().GetStoreList().Where(s => s.State != "Pasif").ToList(), "StoreId", "StoreName", "Mağaza seçiniz"));
            cmbStore.EditValue = _user.StoreId;
            cmbEmployee = AddRow("Personel kaydı", LookUp(employees, "EmployeeId", "FullName", "Personel seçiniz", "Position"));
            var linked = _user.UserId == 0 ? null : employees.FirstOrDefault(e => e.UserId == _user.UserId);
            cmbEmployee.EditValue = linked != null ? (int?)linked.EmployeeId : null;
            cmbRole.SelectedIndexChanged += (s, e) => ShowLink();
            cmbRole.SelectedIndex = _user.RoleId - 1;
            ShowLink();

            txtPhone = AddRow("Telefon", new TextEdit { Text = _user.Phone });
            txtEmail = AddRow("E-posta", new TextEdit { Text = _user.Email });
            chkActive = AddRow("Durum", new CheckEdit { Text = "Aktif", Checked = _user.IsActive });
        }

        // Mağaza yalnızca mağaza müdürü, personel kaydı yalnızca personel hesabı için geçerlidir.
        private void ShowLink()
        {
            cmbStore.Enabled = cmbRole.SelectedIndex + 1 == UserManager.StoreRole;
            cmbEmployee.Enabled = cmbRole.SelectedIndex + 1 == UserManager.PersonnelRole;
        }

        protected override void Save()
        {
            _user.FullName = txtFullName.Text;
            _user.Username = txtUsername.Text;
            _user.RoleId = cmbRole.SelectedIndex + 1;
            _user.StoreId = cmbStore.EditValue as int?;
            _user.Phone = TextOrNull(txtPhone);
            _user.Email = TextOrNull(txtEmail);
            _user.IsActive = chkActive.Checked;
            new UserManager().SaveUser(_user, txtPassword.Text, cmbEmployee.EditValue as int?);
        }
    }
}
