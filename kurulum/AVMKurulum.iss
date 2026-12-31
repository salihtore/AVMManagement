; AVM Yönetim Sistemi kurulum betiği (Inno Setup 6 veya üstü)
; Önce çözümü Release olarak derleyin, sonra bu dosyayı Inno Setup ile derleyin.
; Çıktı: kurulum\cikti\AVMYonetimSistemi_Setup.exe

#define Ad "AVM Yönetim Sistemi"
#define Surum "1.0"
#define Kaynak "..\AVM.UI\bin\Release"

[Setup]
AppId={{7E0B5B0C-6B7E-4C0B-9D7A-2A6F0C5E41A3}
AppName={#Ad}
AppVersion={#Surum}
AppPublisher=Emin Töre
DefaultDirName={autopf}\AVM Yonetim Sistemi
DefaultGroupName={#Ad}
DisableProgramGroupPage=yes
DisableWelcomePage=no
PrivilegesRequired=lowest
OutputDir=cikti
OutputBaseFilename=AVMYonetimSistemi_Setup
SetupIconFile=..\AVM.UI\app.ico
UninstallDisplayIcon={app}\AVM.UI.exe
Compression=lzma2/normal
SolidCompression=yes

[Languages]
Name: "tr"; MessagesFile: "compiler:Languages\Turkish.isl"

[Tasks]
Name: "masaustu"; Description: "Masaüstüne kısayol oluştur"

[Files]
Source: "{#Kaynak}\*"; DestDir: "{app}"; Excludes: "*.pdb,App.config,AVM.Business.dll.config"; Flags: ignoreversion
Source: "..\database\AVMDB.sql"; DestDir: "{app}\database"; Flags: ignoreversion
Source: "..\database\DemoVerisi.sql"; DestDir: "{app}\database"; Flags: ignoreversion
Source: "VeritabaniKur.cmd"; DestDir: "{app}\database"; Flags: ignoreversion

[Icons]
Name: "{autoprograms}\{#Ad}"; Filename: "{app}\AVM.UI.exe"
Name: "{autodesktop}\{#Ad}"; Filename: "{app}\AVM.UI.exe"; Tasks: masaustu

[Run]
Filename: "{app}\database\VeritabaniKur.cmd"; Description: "Örnek veritabanını kur (bu bilgisayarda SQL Server gerekir)"; Flags: postinstall shellexec waituntilterminated skipifsilent
Filename: "{app}\AVM.UI.exe"; Description: "{#Ad} uygulamasını başlat"; Flags: postinstall nowait skipifsilent
