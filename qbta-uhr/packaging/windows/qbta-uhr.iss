; Inno-Setup-Skript für den klassischen Windows-Installer.
; Bauen: iscc /DAppVersion=0.1.0 packaging\windows\qbta-uhr.iss
; (nach `flutter build windows --release`)
#ifndef AppVersion
  #define AppVersion "0.1.0"
#endif

[Setup]
AppId={{6C2B7D1E-4F0B-4E5A-9C1D-5A7B3E2F1001}
AppName=QBTA Uhr
AppVersion={#AppVersion}
AppPublisher=QBTA
DefaultDirName={localappdata}\Programs\QBTA Uhr
DefaultGroupName=QBTA Uhr
PrivilegesRequired=lowest
OutputDir=..\..\build\installer
OutputBaseFilename=qbta-uhr-{#AppVersion}-setup
Compression=lzma2
SolidCompression=yes
SetupIconFile=..\..\windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\qbta_uhr.exe
ArchitecturesInstallIn64BitMode=x64compatible

[Languages]
Name: "de"; MessagesFile: "compiler:Languages\German.isl"
Name: "en"; MessagesFile: "compiler:Default.isl"

[Files]
Source: "..\..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: recursesubdirs ignoreversion

[Icons]
Name: "{group}\QBTA Uhr"; Filename: "{app}\qbta_uhr.exe"
Name: "{userdesktop}\QBTA Uhr"; Filename: "{app}\qbta_uhr.exe"; Tasks: desktopicon

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; Flags: unchecked

[Run]
Filename: "{app}\qbta_uhr.exe"; Flags: nowait postinstall skipifsilent
