# LiveCut Ultra - Windows build (VST3 + Standalone + DSP regression tests).
#   -Clean      delete the build folder first
#   -JuceDir    JUCE source tree (default: $env:JUCE_DIR, C:\JUCE, C:\DEV\JUCE, vendor\JUCE)
#   -NoInstall  build only; skip Install-Windows.ps1
#   -SkipTests  don't build/run the CTest regression tests
param([switch]$Clean, [string]$JuceDir = "", [switch]$NoInstall, [switch]$SkipTests)

$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$logs = Join-Path $root 'Logs'
New-Item -ItemType Directory -Force $logs | Out-Null
$log = Join-Path $logs 'latest-build.log'
$version = (Get-Content (Join-Path $root 'VERSION.txt') -TotalCount 1 -ErrorAction SilentlyContinue)
if (!$version) { $version = 'LiveCut Ultra' }
Set-Content $log "$version - Windows build $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"

function Run-Tool([string]$Exe, [string[]]$ArgsList) {
    & $Exe @ArgsList 2>&1 | ForEach-Object { $_.ToString() } | Tee-Object -FilePath $log -Append
    if ($LASTEXITCODE -ne 0) { throw "$(Split-Path $Exe -Leaf) failed with exit code $LASTEXITCODE" }
}

try {
    # --- CMake ------------------------------------------------------------
    $cmake = (Get-Command cmake -ErrorAction SilentlyContinue).Source
    if (!$cmake -and (Test-Path 'C:\Program Files\CMake\bin\cmake.exe')) { $cmake = 'C:\Program Files\CMake\bin\cmake.exe' }
    if (!$cmake) { throw 'CMake 3.22+ was not found. Install it from cmake.org or with Visual Studio.' }
    $ctest = Join-Path (Split-Path $cmake) 'ctest.exe'

    # --- JUCE -------------------------------------------------------------
    if (!$JuceDir) {
        $JuceDir = @($env:JUCE_DIR, 'C:\JUCE', 'C:\DEV\JUCE', (Join-Path $root 'vendor\JUCE')) |
            Where-Object { $_ -and (Test-Path (Join-Path $_ 'CMakeLists.txt')) } | Select-Object -First 1
    }
    if (!$JuceDir -or !(Test-Path (Join-Path $JuceDir 'CMakeLists.txt'))) {
        throw 'JUCE not found. Run BUILD_WINDOWS.bat -JuceDir C:\path\to\JUCE'
    }
    $JuceDir = (Resolve-Path $JuceDir).Path

    # --- Visual Studio generator -----------------------------------------
    $vswhere = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio\Installer\vswhere.exe'
    $cmakeHelp = (& $cmake --help | Out-String)
    $gen = $null
    foreach ($candidate in @(
            @{ Name = 'Visual Studio 18 2026'; Range = '[18.0,19.0)'; Folder = 'windows-vs18' },
            @{ Name = 'Visual Studio 17 2022'; Range = '[17.0,18.0)'; Folder = 'windows-vs17' })) {
        if ($cmakeHelp -notmatch [regex]::Escape($candidate.Name)) { continue }
        if (Test-Path $vswhere) {
            $found = & $vswhere -latest -products '*' -version $candidate.Range -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
            if (!$found) { continue }
        }
        $gen = $candidate; break
    }
    if (!$gen) { throw 'No compatible Visual Studio 2026/2022 C++ installation and CMake generator found.' }

    $build = Join-Path $root ('build\' + $gen.Folder)
    if ($Clean -and (Test-Path $build)) { Write-Host 'Removing previous build folder...'; Remove-Item -Recurse -Force $build }

    Write-Host "Building $version"
    Write-Host "  Generator: $($gen.Name)"
    Write-Host "  JUCE:      $JuceDir"
    Write-Host "  Build:     $build"
    $tests = if ($SkipTests) { 'OFF' } else { 'ON' }
    Run-Tool $cmake @('-S', $root, '-B', $build, '-G', $gen.Name, '-A', 'x64', "-DJUCE_DIR=$JuceDir", "-DLIVECUT_BUILD_TESTS=$tests")

    $targets = @('LiveCutVariant_VST3', 'LiveCutVariant_Standalone')
    if (!$SkipTests) { $targets += @('KernelSilenceTest', 'SubdivSmokeTest') }
    Run-Tool $cmake (@('--build', $build, '--config', 'Release', '--parallel', '--target') + $targets)

    if (!$SkipTests) {
        Write-Host ''
        Write-Host 'Running DSP regression tests...'
        Run-Tool $ctest @('--test-dir', $build, '-C', 'Release', '--output-on-failure')
    }

    $artefacts = Join-Path $build 'LiveCutVariant_artefacts\Release'
    Set-Content (Join-Path $logs 'latest-build-path.txt') $build
    Write-Host ''
    Write-Host 'BUILD SUCCESS' -ForegroundColor Green
    Write-Host "  VST3:       $artefacts\VST3\LiveCut Ultra.vst3"
    Write-Host "  Standalone: $artefacts\Standalone\LiveCut Ultra.exe"

    if (!$NoInstall) {
        Write-Host ''
        & (Join-Path $PSScriptRoot 'Install-Windows.ps1') -BuildDir $build
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    }
    exit 0
}
catch {
    Write-Host $_ -ForegroundColor Red
    Add-Content $log $_.ToString()
    exit 1
}
