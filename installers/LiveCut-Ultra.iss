; LiveCut Ultra 1.1.0 - Windows installer script (Inno Setup 7)
;
; Recompile: double-click RECOMPILE.bat in this folder, or run
;   "C:\Program Files\Inno Setup 7\ISCC.exe" "LiveCut-Ultra.iss"
; All source paths are relative to this installers folder. Build Release first (BUILD_WINDOWS.bat).
; For a new version, change AppVersion below (keep AppId unchanged so it upgrades in place).
;
; Installer icon: Xenodimensional XA logo. No factory content files or manual to install.
; The Release folder also holds stale "LiveCut Enhanced" artefacts from before the rename, so the
; Standalone .exe is named explicitly. The separate old LiveCut Enhanced plug-in is not touched.

#define AppName      "LiveCut Ultra"
#define AppVersion   "1.1.0"
#define Product      "LiveCut Ultra"
#define Publisher    "Xenodimensional Audio"
#define PublisherURL "https://www.xenodimensional.net"
#define BuildDir     "..\build\windows-vs18\LiveCutVariant_artefacts\Release"
; Bundle goes in Common Files\VST3\Xenodimensional\<Product>\<Product>.vst3
#define Vst3Dest     "{commoncf64}\VST3\Xenodimensional\" + Product + "\" + Product + ".vst3"
; Old development location, removed on install (see [Code])
#define OldVst3      "{commoncf64}\VST3\" + Product + ".vst3"

[Setup]
; AppId identifies this product for upgrades/uninstall. Never reuse it for another plug-in.
AppId={{6FDD5CBC-F9C2-46A4-A35D-2472E0B60392}
AppName={#AppName}
AppVersion={#AppVersion}
AppVerName={#AppName} {#AppVersion}
AppPublisher={#Publisher}
AppPublisherURL={#PublisherURL}
AppSupportURL={#PublisherURL}
AppUpdatesURL={#PublisherURL}
VersionInfoVersion={#AppVersion}
DefaultDirName={commonpf64}\Xenodimensional Audio\{#Product}
DisableProgramGroupPage=yes
UninstallDisplayIcon={app}\{#Product}.exe
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
; Admin is required to write to Program Files and Common Files\VST3.
PrivilegesRequired=admin
OutputDir=.
OutputBaseFilename=LiveCut-Ultra-{#AppVersion}-Windows-Setup
SetupIconFile=XA.ico
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern dynamic
CloseApplications=yes

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[InstallDelete]
; Old shell files may be Hidden/System; remove them so the fresh copies can be written.
Type: files; Name: "{#Vst3Dest}\desktop.ini"
Type: files; Name: "{#Vst3Dest}\Plugin.ico"

[Dirs]
; Read-only folder + desktop.ini = Explorer shows the XA icon on the VST3 bundle.
Name: "{#Vst3Dest}"; Attribs: readonly

[Files]
; VST3 bundle -> C:\Program Files\Common Files\VST3\Xenodimensional\LiveCut Ultra\LiveCut Ultra.vst3
Source: "{#BuildDir}\VST3\{#Product}.vst3\Contents\*"; DestDir: "{#Vst3Dest}\Contents"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "{#BuildDir}\VST3\{#Product}.vst3\Plugin.ico"; DestDir: "{#Vst3Dest}"; Attribs: hidden; Flags: ignoreversion
Source: "{#BuildDir}\VST3\{#Product}.vst3\desktop.ini"; DestDir: "{#Vst3Dest}"; Attribs: hidden system; Flags: ignoreversion

; Standalone -> C:\Program Files\Xenodimensional Audio\LiveCut Ultra
Source: "{#BuildDir}\Standalone\{#Product}.exe"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{autoprograms}\{#Product}"; Filename: "{app}\{#Product}.exe"
Name: "{autodesktop}\{#Product}"; Filename: "{app}\{#Product}.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\{#Product}.exe"; Description: "{cm:LaunchProgram,{#StringChange(Product, '&', '&&')}}"; Flags: nowait postinstall skipifsilent unchecked

[UninstallRun]
; Clear the read-only flag so the uninstaller can remove the VST3 bundle folder.
Filename: "{sys}\attrib.exe"; Parameters: "-r ""{#Vst3Dest}"""; Flags: runhidden; RunOnceId: "ClearVst3ReadOnly"

[Code]
// Earlier development installs put the bundle directly in Common Files\VST3. A second copy of the
// same plug-in confuses hosts, so remove it before installing to VST3\Xenodimensional\<plug-in>.
procedure CurStepChanged(CurStep: TSetupStep);
var
  OldBundle: String;
  ResultCode: Integer;
begin
  if CurStep = ssInstall then
  begin
    OldBundle := ExpandConstant('{#OldVst3}');
    if DirExists(OldBundle) then
    begin
      Exec(ExpandConstant('{sys}\attrib.exe'), '-r -s -h "' + OldBundle + '\*" /s /d', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
      Exec(ExpandConstant('{sys}\attrib.exe'), '-r "' + OldBundle + '"', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
      DelTree(OldBundle, True, True, True);
    end;
  end;
end;
