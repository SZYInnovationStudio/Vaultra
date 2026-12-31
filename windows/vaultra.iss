#ifndef Version
  #error Version is required. Use tool/package.ps1.
#endif
#define AppDir "..\build\windows\x64\runner\Release"
[Setup]
AppId={{6946CA43-28C4-482F-B240-5AA5B63F32A3}
AppName=Vaultra
AppVersion={#Version}
AppPublisher=SZY Innovation Studio
AppPublisherURL=https://github.com/SZYInnovationStudio/Vaultra
AppUpdatesURL=https://github.com/SZYInnovationStudio/Vaultra/releases
DefaultDirName={localappdata}\Programs\Vaultra
DefaultGroupName=Vaultra
UsePreviousAppDir=yes
UsePreviousTasks=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0.17763
DisableProgramGroupPage=yes
DisableDirPage=auto
DisableWelcomePage=no
WizardStyle=modern
SetupIconFile=runner\resources\app_icon.ico
UninstallDisplayIcon={app}\vaultra.exe
OutputDir=..\dist
OutputBaseFilename=Vaultra-{#Version}-windows-amd64-setup
Compression=lzma2
SolidCompression=yes
AppMutex=Local\cn.szystudio.vaultra
CloseApplications=no
RestartApplications=no
SetupLogging=no
[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"
Name: "zhCN"; MessagesFile: "compiler:Languages\ChineseSimplified.isl"
Name: "zhTW"; MessagesFile: "compiler:Languages\ChineseTraditional.isl"
[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked
[Files]
Source: "..\docs\*.md"; DestDir: "{app}\docs"; Flags: ignoreversion
Source: "{#AppDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "..\LICENSE"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\THIRD_PARTY_NOTICES.txt"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\README*.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\RELEASE_NOTES.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\pubspec.lock"; DestDir: "{app}"; Flags: ignoreversion
Source: "installed.marker"; DestDir: "{app}"; Flags: ignoreversion
[Icons]
Name: "{autoprograms}\Vaultra"; Filename: "{app}\vaultra.exe"; WorkingDir: "{app}"
Name: "{autodesktop}\Vaultra"; Filename: "{app}\vaultra.exe"; WorkingDir: "{app}"; Tasks: desktopicon
[Run]
Filename: "{app}\vaultra.exe"; WorkingDir: "{app}"; Description: "{cm:LaunchProgram,Vaultra}"; Flags: nowait postinstall skipifsilent
Filename: "{app}\vaultra.exe"; WorkingDir: "{app}"; Flags: nowait; Check: Updating
[Code]
function OpenProcess(Access: LongWord; Inherit: Boolean; ProcessID: LongWord): THandle;
  external 'OpenProcess@kernel32.dll stdcall';
function WaitForSingleObject(Handle: THandle; Timeout: LongWord): LongWord;
  external 'WaitForSingleObject@kernel32.dll stdcall';
function CloseHandle(Handle: THandle): Boolean;
  external 'CloseHandle@kernel32.dll stdcall';

function Updating: Boolean;
begin
  Result := WizardSilent and (StrToIntDef(ExpandConstant('{param:updatefrom|0}'), 0) > 0);
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var
  Command: String;
begin
  if (CurUninstallStep = usUninstall) and
     RegQueryStringValue(HKCU, 'Software\Microsoft\Windows\CurrentVersion\Run', 'Vaultra', Command) and
     (CompareText(Command, '"' + ExpandConstant('{app}\vaultra.exe') + '" --vaultra-login') = 0) then
    RegDeleteValue(HKCU, 'Software\Microsoft\Windows\CurrentVersion\Run', 'Vaultra');
end;

function InitializeSetup: Boolean;
var
  Process: THandle;
begin
  Result := True;
  if not Updating then Exit;
  Process := OpenProcess($00100000, False, StrToIntDef(ExpandConstant('{param:updatefrom|0}'), 0));
  if Process <> 0 then begin
    Result := WaitForSingleObject(Process, 30000) = 0;
    CloseHandle(Process);
  end;
end;
