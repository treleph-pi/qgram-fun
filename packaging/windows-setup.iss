#define MyAppName "QGram Desktop"
#define MyAppExeName "QGram Desktop.exe"

[Setup]
AppId={{09B03B74-0642-4A43-9A1D-34B46B294228}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
DefaultDirName={localappdata}\Programs\QGram Desktop
DefaultGroupName={#MyAppName}
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir={#ReleasePath}
OutputBaseFilename=QGram-Desktop-{#MyAppVersion}-windows-x64-setup
Compression=lzma2
SolidCompression=yes
SetupIconFile=..\assets\qgram-windows.ico
UninstallDisplayIcon={app}\{#MyAppExeName}

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
Source: "{#ReleasePath}\{#MyAppExeName}"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#ReleasePath}\LICENSE"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#ReleasePath}\README.txt"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#ReleasePath}\modules\*"; DestDir: "{app}\modules"; Flags: ignoreversion recursesubdirs createallsubdirs skipifsourcedoesntexist

[Icons]
Name: "{group}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
