using System;
using System.Collections.Generic;
using System.Data.Entity;
using System.Linq;
using AVM.Core.Entities;
using AVM.DataAccess;

namespace AVM.Business
{
    public class CommunicationManager
    {
        private UnitOfWork _uow;

        public CommunicationManager()
        {
            _uow = new UnitOfWork();
        }

        public void SendAnnouncement(string title, string content)
        {
            if (string.IsNullOrWhiteSpace(title) || string.IsNullOrWhiteSpace(content))
                throw new Exception("Başlık ve içerik zorunludur.");
            if (title.Trim().Length > 100) throw new Exception("Başlık en fazla 100 karakter olabilir.");

            var announcement = new Announcement
            {
                Title = title.Trim(),
                Content = content,
                CreatedDate = DateTime.Now,
                IsActive = true
            };
            _uow.Announcements.Add(announcement);
            _uow.Save();
        }

        public List<Announcement> GetActiveAnnouncements()
        {
            return _uow.Announcements.GetAll()
                .Where(a => a.IsActive)
                .OrderByDescending(a => a.CreatedDate)
                .ToList();
        }

        /// <summary>
        /// Mesaj gönderilebilecek aktif kullanıcılar.
        /// </summary>
        public List<User> GetRecipients(int userId)
        {
            return _uow.Users.GetAll()
                .Where(u => u.IsActive && u.UserId != userId)
                .OrderBy(u => u.RoleId).ThenBy(u => u.FullName)
                .ToList();
        }

        public void SendMessage(int senderId, int receiverId, string content)
        {
            if (string.IsNullOrWhiteSpace(content)) throw new Exception("Mesaj boş olamaz.");
            if (senderId == receiverId) throw new Exception("Kendinize mesaj gönderemezsiniz.");

            var msg = new Message
            {
                SenderId = senderId,
                ReceiverId = receiverId,
                Content = content.Trim(),
                SentDate = DateTime.Now,
                IsRead = false
            };
            _uow.Messages.Add(msg);
            _uow.Save();
        }

        public List<Message> GetMessagesForUser(int userId)
        {
            return _uow.Messages.GetAll()
                .Include(m => m.Sender)
                .Where(m => m.ReceiverId == userId)
                .OrderByDescending(m => m.SentDate)
                .ToList();
        }

        public List<Message> GetSentMessages(int userId)
        {
            return _uow.Messages.GetAll()
                .Include(m => m.Receiver)
                .Where(m => m.SenderId == userId)
                .OrderByDescending(m => m.SentDate)
                .ToList();
        }

        public int GetUnreadCount(int userId)
        {
            return _uow.Messages.GetAll().Count(m => m.ReceiverId == userId && !m.IsRead);
        }

        /// <summary>
        /// Mesajı yalnızca alıcısı okundu yapabilir.
        /// </summary>
        public void MarkAsRead(int messageId, int userId)
        {
            var message = _uow.Messages.Get(messageId);
            if (message == null || message.ReceiverId != userId || message.IsRead) return;
            message.IsRead = true;
            _uow.Save();
        }

        /// <summary>
        /// Duyuruyu yayından kaldırır; kayıt veritabanında kalır.
        /// </summary>
        public void DeleteAnnouncement(int id)
        {
            var announcement = _uow.Announcements.Get(id);
            if (announcement == null) return;
            announcement.IsActive = false;
            _uow.Save();
        }
    }
}
