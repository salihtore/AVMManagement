# AVM Yönetim Sistemi - Proje Sunum Raporu

---

## 1. Proje Özeti
AVM Yönetim Sistemi, alışveriş merkezlerinin idari, finansal ve operasyonel süreçlerini tek bir merkezden yönetmelerini sağlayan kapsamlı bir masaüstü yazılımıdır. Proje, AVM yönetiminin, mağaza kiracılarının ve personellerin ihtiyaçlarına yönelik modüler bir yapıda geliştirilmiştir.

## 2. Teknik Mimari
Proje, endüstri standartlarına uygun, ölçeklenebilir ve n-katmanlı (N-Layered) bir mimari ile geliştirilmiştir.

*   **Dil ve Platform:** C# / .NET Framework 4.8 (Windows Forms)
*   **Arayüz Teknolojisi:** DevExpress UI Kütüphanesi (Modern ve kullanıcı dostu arayüzler için)
*   **Veritabanı:** Microsoft SQL Server
*   **ORM (Veri Erişimi):** Entity Framework 6 (varlık sınıfları ve `DbContext`; şema `database/AVMDB.sql` betiğiyle kurulur)
*   **Tasarım Desenleri:**
    *   *Repository Pattern:* Veri erişiminin soyutlanması.
    *   *Unit of Work Pattern:* İşlemlerin toplu ve güvenli (transactional) yönetilmesi.

---

## 3. Modüller ve Özellikler

Sistem, kullanıcı rollerine göre ayrıştırılmış üç ana panelden oluşur:

### A. Yönetici Paneli (Admin Dashboard)
AVM'nin genel yönetiminin yapıldığı, tüm yetkilere sahip paneldir.
1.  **Ana Sayfa:** Aylık gelir, gider, net kazanç ve doluluk oranını, ayrıca bekleyen kira ödemelerini gösteren yönetici panosu.
2.  **Mağaza Yönetimi:** Mağazaların kart görünümünde listelenmesi, eklenmesi, düzenlenmesi ve kira geçmişinin görüntülenmesi.
3.  **Kiracı ve Sözleşme Yönetimi:**
    *   Kiracı firmaların yetkili ve iletişim bilgileri.
    *   Kira sözleşmesi ekleme (tarih, bedel, depozito, ödeme günü, isteğe bağlı ciro payı) ve fesih. Aynı mağazaya çakışan sözleşme girilemez.
4.  **Finansal Yönetim:**
    *   *Kira Ödemeleri:* Aylık kiraların oluşturulması, geciken kiraya gecikme bedeli hesaplanması, tam ve kısmi ödeme alınması.
    *   *Gider Yönetimi:* AVM ortak giderlerinin kaydı.
    *   *Ciro Takibi:* Mağazaların girdiği ciroların son 30 gün için tablo ve grafikle raporlanması.
5.  **İnsan Kaynakları:** Tüm AVM ve mağaza personelinin tek listede yönetilmesi, AVM personeline vardiya ve görev atanması.
6.  **Talep Yönetimi:**
    *   *Teknik Servis:* Mağazalardan gelen arıza/destek taleplerinin karşılanması.
    *   *İzin Yönetimi:* AVM personellerinin izin taleplerinin onaylanması.
7.  **Duyurular ve Mesajlar:** Tüm kullanıcılara duyuru yayınlama, tek tek kullanıcılarla mesajlaşma.
8.  **Kullanıcılar:** Giriş hesaplarının eklenmesi, rol atanması, şifre sıfırlanması ve pasife alınması.

### B. Mağaza Paneli (Tenant Dashboard)
Mağaza müdürlerinin kendi operasyonlarını yürüttüğü paneldir.
1.  **Kendi Personelleri:** Sadece kendi mağazasında çalışanları görme ve yönetme.
2.  **Ciro ve Kira:** Günlük hasılatın girilmesi, kira geçmişinin ve güncel borcun görüntülenmesi.
3.  **Talep Oluşturma:**
    *   *Arıza Bildirimi:* AVM yönetimine "Klima arızası", "Temizlik" gibi taleplerin iletilmesi.
    *   *İzin Onayı:* Kendi personelinin izin taleplerinin onaylanması veya sebep yazılarak reddedilmesi.

### C. Personel Paneli
Bireysel çalışanların (Güvenlik, Temizlik) sisteme giriş yaptığı kısıtlı ekran.
*   Kendi vardiya bilgilerini görüntüleme.
*   Kendisine atanan görevleri (Devriye, Temizlik vb.) takip etme ve tamamlama.
*   İzin talebi oluşturma, duyuruları okuma, mesajlaşma.

---

## 4. İş Akışları (Business Logic)
Proje, sadece veri tutmanın ötesinde operasyonel iş akışlarını otomatikleştirir:
*   **Dinamik Giriş:** Kullanıcı rolüne (Yönetici/Mağaza/Personel) göre otomatik olarak doğru panele yönlendirilir. Mağaza kullanıcıları sadece yetkili oldukları mağazanın verilerine erişebilir.
*   **İzin Onay Mekanizması:** Bir mağaza personelinin izin talebi sistemde kayıt altına alınır ve reddedilirse sebebiyle birlikte saklanır.
*   **Gecikme Bedeli:** Vadesi geçen kiranın ödenmemiş kısmına günlük %0,15 gecikme bedeli işler. Tutar ödeme anında kesinleşir.
*   **Ciro Bazlı Kira:** Sözleşmede ciro payı varsa aylık kira, sabit kira ile önceki ay cirosunun belirlenen yüzdesinden büyük olanıdır.
*   **Veri Bütünlüğü:** Tablolar arası ilişkiler veritabanında yabancı anahtarlarla korunur. Geçmiş kaydı olan mağaza, kiracı ve personel silinmez, pasife alınır.
*   **Şifre Güvenliği:** Şifreler düz metin olarak değil, PBKDF2-SHA256 özeti olarak saklanır.
*   **Otomatik Testler:** İş kuralları, ayrı bir test veritabanında çalışan 31 otomatik testle doğrulanır.

## 5. Kullanıcı Deneyimi (UX)
*   **Modern Arayüz:** Tüm ekranlar DevExpress bileşenleri ve ortak bir tasarım katmanıyla aynı renk, yazı tipi ve düzeni kullanır.
*   **Hız ve Erişim:** Sol menü modülleri gruplar halinde listeler. Bekleyen izin, talep ve okunmamış mesaj sayıları menüde rozet olarak görünür.
*   **Raporlama:** Kira ve ciro gibi listeler Excel'e aktarılabilir.

## 6. Özet
Bu proje, bir AVM'nin karmaşık yönetim süreçlerini (Kira, Personel, Teknik Servis) dijitalleştirerek şeffaf, ölçülebilir ve yönetilebilir bir yapıya kavuşturmuştur. Hem teknik altyapısı hem de kullanıcı odaklı tasarımı ile gerçek hayatta kullanıma uygun, sağlam bir temel üzerindedir.
