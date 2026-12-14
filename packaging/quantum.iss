#define MyAppName "Quantum"
#define MyAppPublisher "Mouloud Guenane"
#define MyAppURL "https://github.com/akimov-256/Quantum"
#define MyAppExeName "Quantum.exe"
#define NativeHostExeName "QuantumNativeHost.exe"
#define NativeHostName "com.mouloud_guenane.quantum"
#define ChromeExtensionId "amplpanejdkenkfiidednahiodkkeljd"

[Setup]
AppId={{B6C1E1B0-6F0D-4A6E-9C1D-9F1A2E3B4C5D}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
AppPublisherURL={#MyAppURL}
AppSupportURL={#MyAppURL}
AppUpdatesURL={#MyAppURL}
DefaultDirName={autopf}\{#MyAppName}
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=yes
OutputDir=..\installer-output
OutputBaseFilename=Quantum-{#MyAppVersion}-Setup
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
UninstallDisplayIcon={app}\{#MyAppExeName}
ArchitecturesInstallIn64BitMode=x64compatible
SetupIconFile=..\qml\assets\icons\icon.ico
LicenseFile=..\LICENSE

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "Create a desktop shortcut"; GroupDescription: "Additional shortcuts:"
Name: "startup"; Description: "Start {#MyAppName} when Windows starts"; GroupDescription: "Startup options:"

[Files]
Source: "{#MyAppExeDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Registry]
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueType: string; ValueName: "{#MyAppName}"; ValueData: "{app}\{#MyAppExeName}"; Tasks: startup; Flags: uninsdeletevalue

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "Launch {#MyAppName}"; Flags: nowait postinstall skipifsilent

[UninstallDelete]
Type: files; Name: "{app}\{#NativeHostName}.chromium.json"
Type: files; Name: "{app}\{#NativeHostName}.firefox.json"

[Code]
const
  NativeHostName = '{#NativeHostName}';
  ChromeExtensionId = '{#ChromeExtensionId}';

// Build the manifest JSON content with the real absolute path to the host exe.
// Backslashes are doubled because JSON requires escaping.
function BuildManifest(const AllowedKey, AllowedValue: String): String;
var
  HostExePath: String;
begin
  HostExePath := ExpandConstant('{app}\{#NativeHostExeName}');
  StringChangeEx(HostExePath, '\', '\\', True);

  Result :=
    '{' + #13#10 +
    '  "name": "' + NativeHostName + '",' + #13#10 +
    '  "description": "Quantum Native Host",' + #13#10 +
    '  "path": "' + HostExePath + '",' + #13#10 +
    '  "type": "stdio",' + #13#10 +
    '  "' + AllowedKey + '": ["' + AllowedValue + '"]' + #13#10 +
    '}' + #13#10;
end;

function WriteManifest(const Suffix, AllowedKey, AllowedValue: String): String;
begin
  Result := ExpandConstant('{app}\') + NativeHostName + Suffix + '.json';
  if not SaveStringToFile(Result, BuildManifest(AllowedKey, AllowedValue), False) then
    MsgBox('Quantum: failed to write ' + Result, mbError, MB_OK);
end;

procedure RegisterNativeHost();
var
  Chromium, Firefox: String;
begin
  Chromium := WriteManifest('.chromium', 'allowed_origins',
    'chrome-extension://' + ChromeExtensionId + '/');
  Firefox := WriteManifest('.firefox', 'allowed_extensions',
    'qdm-integration@mouloud-guenane');

  RegWriteStringValue(HKLM,
    'Software\Google\Chrome\NativeMessagingHosts\' + NativeHostName, '', Chromium);
  RegWriteStringValue(HKLM,
    'Software\Microsoft\Edge\NativeMessagingHosts\' + NativeHostName, '', Chromium);
  RegWriteStringValue(HKLM,
    'Software\Mozilla\NativeMessagingHosts\' + NativeHostName, '', Firefox);
end;

procedure UnregisterNativeHost();
begin
  RegDeleteKeyIncludingSubkeys(HKLM,
    'Software\Google\Chrome\NativeMessagingHosts\' + NativeHostName);
  RegDeleteKeyIncludingSubkeys(HKLM,
    'Software\Microsoft\Edge\NativeMessagingHosts\' + NativeHostName);
  RegDeleteKeyIncludingSubkeys(HKLM,
    'Software\Mozilla\NativeMessagingHosts\' + NativeHostName);
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep = ssPostInstall then
    RegisterNativeHost();
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
begin
  if CurUninstallStep = usUninstall then
    UnregisterNativeHost();
end;