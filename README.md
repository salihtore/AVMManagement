# AVM Yönetim Sistemi

AVM Yönetim Sistemi, alışveriş merkezlerinin operasyonel süreçlerini merkezi ve modüler bir yapıyla yönetmek amacıyla geliştirilmiş bir masaüstü uygulamasıdır. Mağaza kiralama, kira tahsilatı, gider ve ciro takibi, personel yönetimi, teknik servis ve izin talepleri tek bir uygulamada toplanmıştır.

## Projenin Amacı

- Manuel yürütülen AVM yönetim süreçlerini yazılım destekli hale getirmek
- Veri kaybı ve iletişim gecikmelerini azaltmak
- Yönetim, kiracı ve personel arasındaki etkileşimi tek sistem üzerinden yürütmek
- Katmanlı mimari, veritabanı tasarımı ve iş mantığı ayrımını uygulamak

## Kullanıcı Rolleri ve Modüller

**Yönetici**
- Ana sayfa: aylık gelir, gider, net kazanç, doluluk oranı ve bekleyen kira ödemeleri
- Mağaza, kiracı ve sözleşme yönetimi (sözleşme ekleme ve feshetme)
- Kira tahakkuku, gecikme bedeli, tam ve kısmi ödeme alma, mağaza bazında kira geçmişi
- Gider kayıtları ve son 30 günün ciro raporu
- Personel yönetimi, vardiya ve görev atama
- Teknik servis talepleri, AVM personelinin izin onayları, duyurular
- Kullanıcı hesapları: ekleme, rol atama, şifre sıfırlama, pasife alma

**Mağaza Müdürü**
- Mağazanın güncel kira borcu, kira geçmişi, son 14 günün ciro grafiği ve duyurular
- Günlük ciro bildirimi
- Kendi mağazasının personeli ve izin onayları
- Teknik servis talebi oluşturma

**Personel**
- Vardiyalarını ve görevlerini görüntüleme, görev tamamlama
- İzin talebi oluşturma
- Sıradaki vardiya, açık görev ve okunmamış mesaj özeti

**Tüm roller:** uygulama içi mesajlaşma ve şifre değiştirme

Kira, ciro, gider, kiracı, personel ve talep listeleri Excel ve PDF olarak dışa aktarılabilir.

## Mimari

Proje N-katmanlı mimariyle geliştirilmiştir.

| Proje | Sorumluluk |
| :--- | :--- |
| `AVM.Core` | Varlık sınıfları ve oturum bilgisi |
| `AVM.DataAccess` | Entity Framework bağlamı, Repository ve Unit of Work |
| `AVM.Business` | İş kuralları ve doğrulamalar |
| `AVM.UI` | Windows Forms ve DevExpress arayüzü. Ortak tasarım bileşenleri `Common` klasöründedir |
| `AVM.Tests` | İş katmanının otomatik testleri |

## Teknolojiler

C#, .NET Framework 4.8, Windows Forms, DevExpress 25.1, Entity Framework 6.4, Microsoft SQL Server, MSTest

## Kurulum

Gereksinimler: Visual Studio 2022 (.NET masaüstü geliştirme iş yükü), SQL Server ve ilk derlemede NuGet paketlerinin inmesi için internet bağlantısı.

1. SSMS'te `database/AVMDB.sql` dosyasını açıp çalıştırın. Betik `AVMDB` veritabanını, tabloları ve örnek verileri oluşturur. Veritabanı zaten kuruluysa hiçbir şeyi değiştirmeden durur.
2. İsteğe bağlı: örnek verileri bugünün tarihine göre tamamlamak için `database/DemoVerisi.sql` dosyasını çalıştırın. Betik yalnızca eksik kayıtları ekler.
3. SQL Server varsayılan örnek (`localhost`) değilse `AVM.UI/App.config` içindeki `Data Source` değerini değiştirin (örneğin `.\SQLEXPRESS`). Bağlantı Windows kimlik doğrulaması kullanır.
4. `AVMManagement.sln` dosyasını açın, `AVM.UI` projesini başlangıç projesi yapın ve çalıştırın.

### Kurulum Dosyası (setup.exe)

`AVM.UI` Release olarak derlendikten sonra `kurulum/AVMKurulum.iss` Inno Setup 6 ile derlenir; `kurulum/cikti/AVMYonetimSistemi_Setup.exe` oluşur. Kurulum sihirbazının son adımı istenirse örnek veritabanını da kurar.

### Örnek Hesaplar

Örnek hesapların tamamında şifre `123456`'dır.

| Rol | Kullanıcı adı |
| :--- | :--- |
| Yönetici | `admin` |
| Mağaza | `mavi_mudur`, `starbucks_mudur`, `burger_mudur` |
| Personel | `guvenlik_sef`, `temizlik_sef` |

## Başlıca İş Kuralları

- Şifreler veritabanında PBKDF2-SHA256 özeti olarak tutulur, pasif kullanıcılar giriş yapamaz.
- Aynı sözleşme ve ay için ikinci kira kaydı oluşmaz. Kalan borçtan fazla ödeme alınmaz.
- Vadesi geçen kiraya, ödenmemiş anapara üzerinden günlük %0,15 gecikme bedeli işler. Oran `RentManager.DailyLateFeeRate` sabitindedir.
- Sözleşmede ciro payı tanımlıysa aylık kira, sabit kira ile önceki ay cirosunun bu yüzdesinden büyük olanıdır.
- Bir mağazada tarihleri çakışan iki sözleşme bulunamaz.
- Aktif kiracısı olan mağaza silinemez. Geçmiş kaydı olan mağaza, kiracı ve personel silinmez, pasife alınır.
- Bir personele çakışan vardiya, bir mağazaya aynı gün için ikinci ciro girilemez. Onaylı izindeki personele vardiya yazılamaz.
- Sistemde en az bir aktif yönetici hesabı kalmak zorundadır.

## Belgeler

- [Proje raporu (PDF)](NTP-Rapor-AVM-Yonetim-Sistemi.pdf)
- [Veritabanı ilişki şeması](database/AVMDB_Iliski_Semasi.png)

## Testler

`AVM.Tests` projesinde şifreleme, giriş, kullanıcı, kira ve ödeme, gecikme bedeli, ciro payı, sözleşme, mesaj, mağaza, personel, izin, vardiya ve ciro kurallarını sınayan 31 otomatik test vardır. Testler SQL Server LocalDB üzerinde ayrı bir `AVMDB_Test` veritabanı kullanır, `AVMDB`'ye dokunmaz. Visual Studio'da **Test > Run All Tests** ile çalıştırılır.

## Bilinen Sınırlar ve Gelecek Geliştirmeler

- Gecikme bedeli oranı kodda sabittir, arayüzden değiştirilemez.
- Aylık kiralar otomatik değil, yöneticinin düğmeye basmasıyla oluşturulur.
- Ciro tahmini, mobil uygulama için API katmanı ve daha ayrıntılı raporlar planlanan geliştirmelerdir.
