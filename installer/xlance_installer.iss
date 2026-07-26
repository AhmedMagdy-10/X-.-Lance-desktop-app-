; ============================================================
;  X . Lance — Inno Setup Installer Script
;  لإنشاء الـ Setup.exe:
;    1. ثبّت Inno Setup 6: https://jrsoftware.org/isdl.php
;    2. شغّل: iscc installer\xlance_installer.iss
;       أو افتح الملف في Inno Setup GUI واضغط Build
; ============================================================

#define AppName      "X . Lance"
#define AppNameSafe  "XLance"
#define AppVersion   "1.0.0"
#define AppPublisher "X . Lance"
#define AppExeName   "xlance_desktop.exe"
#define ReleaseDir   "..\build\windows\x64\runner\Release"

[Setup]
; معلومات التطبيق
AppId=A3F2C1D0-8B4E-4F7A-9C6D-2E1B0A5F3D8C
AppName={#AppName}
AppVersion={#AppVersion}
AppVerName={#AppName} v{#AppVersion}
AppPublisher={#AppPublisher}
AppCopyright=Copyright (C) 2025 {#AppPublisher}

; مسار التثبيت الافتراضي (داخل Program Files)
DefaultDirName={autopf}\{#AppNameSafe}
DefaultGroupName={#AppName}
DisableProgramGroupPage=yes

; ملف الـ Setup الناتج
OutputDir=output
OutputBaseFilename=XLance_Setup_v{#AppVersion}

; أيقونة الـ Setup
SetupIconFile=..\windows\runner\resources\app_icon.ico

; ضغط عالي لتصغير حجم الملف
Compression=lzma2/ultra64
SolidCompression=yes
LZMAUseSeparateProcess=yes

; إعدادات الواجهة
WizardStyle=modern
WizardResizable=no

; متطلبات النظام
MinVersion=10.0
ArchitecturesInstallIn64BitMode=x64compatible

; الأذونات — المستخدم الحالي فقط (لا يحتاج Admin)
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog

; لا يحتاج إعادة تشغيل
RestartIfNeededByRun=no

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
; اختيارات إضافية للمستخدم أثناء التثبيت
Name: "desktopicon"; Description: "Create a &desktop shortcut"; GroupDescription: "Additional shortcuts:"
Name: "startmenuicon"; Description: "Create a &Start Menu shortcut"; GroupDescription: "Additional shortcuts:"

[Files]
; كل محتوى مجلد Release (الـ exe + الـ DLLs + مجلد data)
Source: "{#ReleaseDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
; اختصار قائمة Start
Name: "{group}\{#AppName}"; Filename: "{app}\{#AppExeName}"; IconFilename: "{app}\{#AppExeName}"; Tasks: startmenuicon

; اختصار سطح المكتب
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\{#AppExeName}"; IconFilename: "{app}\{#AppExeName}"; Tasks: desktopicon

; اختصار إلغاء التثبيت في Start Menu
Name: "{group}\Uninstall {#AppName}"; Filename: "{uninstallexe}"; Tasks: startmenuicon

[Run]
; خيار تشغيل البرنامج مباشرةً بعد التثبيت
Filename: "{app}\{#AppExeName}"; Description: "Launch {#AppName} now"; Flags: nowait postinstall skipifsilent

[UninstallDelete]
; تنظيف المجلد عند إلغاء التثبيت
; ملاحظة: قاعدة البيانات في AppData\Roaming لا تُحذف تلقائياً لحماية بيانات العميل
Type: filesandordirs; Name: "{app}"

[Messages]
WelcomeLabel2=This will install [name/ver] on your computer.%n%n%nIMPORTANT: Your rental data is stored safely in your Windows user profile (AppData) and will NOT be deleted if you uninstall or update the program.%n%nClick Next to continue.
FinishedHeadingLabel=Installation Complete
FinishedLabel=X . Lance has been installed successfully on your computer.%n%nYou can launch the application from the desktop shortcut or Start Menu.
