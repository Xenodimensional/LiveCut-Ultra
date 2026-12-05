# LiveCut Ultra - Windows install of the latest Release build (Xenodimensional layout).
#   VST3       -> Common Files\VST3\Xenodimensional\LiveCut Ultra\LiveCut Ultra.vst3  (XA folder icon)
#   Standalone -> Program Files\Xenodimensional Audio\LiveCut Ultra\LiveCut Ultra.exe
# The old "LiveCut Enhanced" plug-in is a different plug-in (other vendor/IDs) and is left installed
# so existing projects keep loading it. A stray top-level VST3\LiveCut Ultra.vst3 dev copy is removed.
# Asks for administrator rights (UAC). Close any DAW using the plug-in first.
#   -BuildDir  build folder (default: Logs\latest-build-path.txt, else build\windows-vs18)
param([string]$BuildDir = '', [switch]$Elevated)

$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$logs = Join-Path $root 'Logs'
New-Item -ItemType Directory -Force $logs | Out-Null
$installLog = Join-Path $logs 'latest-install.log'
$product = 'LiveCut Ultra'

if (!$BuildDir) {
    $hint = Join-Path $logs 'latest-build-path.txt'
    if (Test-Path $hint) { $BuildDir = (Get-Content $hint -Raw).Trim() } else { $BuildDir = Join-Path $root 'build\windows-vs18' }
}
$artefacts = Join-Path $BuildDir 'LiveCutVariant_artefacts\Release'
$vst = Join-Path $artefacts "VST3\$product.vst3"
$exe = Join-Path $artefacts "Standalone\$product.exe"
if (!(Test-Path -LiteralPath (Join-Path $vst "Contents\x86_64-win\$product.vst3")) -or !(Test-Path -LiteralPath $exe)) {
    Write-Host "Build artefacts missing at $artefacts - run BUILD_WINDOWS.bat first." -ForegroundColor Red
    exit 1
}

# --- Elevate if needed ----------------------------------------------------
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (!$isAdmin) {
    Write-Host 'Requesting administrator rights to install into Common Files\VST3 and Program Files...'
    try {
        $argList = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$PSCommandPath`"", '-BuildDir', "`"$BuildDir`"", '-Elevated')
        $p = Start-Process powershell.exe -ArgumentList $argList -Verb RunAs -Wait -PassThru
        if (Test-Path $installLog) { Get-Content $installLog | Write-Host }
        exit $p.ExitCode
    }
    catch {
        Write-Warning "Administrator rights were declined. Copy '$vst' into '$env:CommonProgramFiles\VST3\Xenodimensional\$product\' by hand."
        Start-Process explorer.exe -ArgumentList "`"$(Split-Path $vst)`""
        exit 1
    }
}

function Clear-BundleAttributes([string]$Path) {
    if (Test-Path -LiteralPath $Path) {
        & attrib.exe -r $Path | Out-Null
        & attrib.exe -r -h -s "$Path\*" /s /d 2>$null | Out-Null
    }
}

Start-Transcript -Path $installLog -Force | Out-Null
$status = 0
try {
    $vstRoot = Join-Path $env:CommonProgramFiles 'VST3'
    $productDir = Join-Path $vstRoot "Xenodimensional\$product"
    $target = Join-Path $productDir "$product.vst3"
    New-Item -ItemType Directory -Force $productDir | Out-Null
    Clear-BundleAttributes $target

    Write-Host 'Installing VST3'
    Write-Host "  from: $vst"
    Write-Host "  to:   $target"
    # ROBOCOPY /MIR mirrors the bundle and removes stale files; exit codes 0-7 mean success.
    & robocopy.exe $vst $target /MIR /R:2 /W:1 /NFL /NDL /NJH /NJS /NP | Out-Null
    if ($LASTEXITCODE -ge 8) { throw "Copy failed (robocopy $LASTEXITCODE). Is a DAW still running with $product loaded?" }

    # XA folder icon: hidden Plugin.ico + hidden/system desktop.ini, read-only bundle folder.
    $ico = Join-Path $root 'Assets\XA.ico'
    if (Test-Path -LiteralPath $ico) {
        Copy-Item -LiteralPath $ico -Destination (Join-Path $target 'Plugin.ico') -Force
        Set-Content -LiteralPath (Join-Path $target 'desktop.ini') -Value @('[.ShellClassInfo]', 'IconResource=Plugin.ico,0') -Encoding ASCII
        & attrib.exe +h +s (Join-Path $target 'desktop.ini') | Out-Null
        & attrib.exe +h (Join-Path $target 'Plugin.ico') | Out-Null
        & attrib.exe +r $target | Out-Null
    }
    Write-Host '[OK] VST3 installed.'

    # Remove a top-level dev copy so hosts don't list LiveCut Ultra twice.
    $stray = Join-Path $vstRoot "$product.vst3"
    if (Test-Path -LiteralPath $stray) {
        Clear-BundleAttributes $stray
        Remove-Item -LiteralPath $stray -Recurse -Force
        Write-Host "Removed old copy: $stray"
    }

    $standaloneDir = Join-Path $env:ProgramFiles "Xenodimensional Audio\$product"
    New-Item -ItemType Directory -Force $standaloneDir | Out-Null
    Copy-Item -LiteralPath $exe -Destination $standaloneDir -Force
    Write-Host "[OK] Standalone installed to $standaloneDir"
    Write-Host 'Rescan plug-ins in your DAW: LiveCut Ultra appears under Xenodimensional.'
}
catch {
    Write-Host $_ -ForegroundColor Red
    $status = 1
}
Stop-Transcript | Out-Null
if ($status -ne 0 -and $Elevated) { Read-Host 'Install failed - press Enter to close' | Out-Null }
exit $status
