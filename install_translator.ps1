# ============================================================
# XUnity.AutoTranslator - Auto Installer
# Supports: Mono x86/x64 AND IL2CPP x86/x64
# ============================================================

function Write-Header {
    Write-Host ""
    Write-Host "============================================================" -ForegroundColor Cyan
    Write-Host "   XUnity.AutoTranslator - Auto Installer" -ForegroundColor Cyan
    Write-Host "   Support: Mono x86/x64 | IL2CPP x86/x64" -ForegroundColor Cyan
    Write-Host "============================================================" -ForegroundColor Cyan
    Write-Host ""
}

function Get-ExeArchitecture {
    param([string]$ExePath)
    try {
        $stream = [System.IO.File]::OpenRead($ExePath)
        $buffer = New-Object byte[] 4096
        $stream.Read($buffer, 0, 4096) | Out-Null
        $stream.Close()
        $peOffset = [BitConverter]::ToUInt32($buffer, 0x3c)
        $machine  = [BitConverter]::ToUInt16($buffer, $peOffset + 4)
        if ($machine -eq 0x8664) { return "x64" }
        elseif ($machine -eq 0x014c) { return "x86" }
        else { return "unknown" }
    } catch { return "unknown" }
}

function Is-IL2CPP {
    param([string]$GameDir)
    # IL2CPP games always have GameAssembly.dll in the root folder
    return (Test-Path -LiteralPath (Join-Path $GameDir "GameAssembly.dll"))
}

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path

# --- Source paths (Mono) ---
$MonoBepInEx64  = Join-Path $ScriptDir "BepInEx"
$MonoBepInEx32  = Join-Path $ScriptDir "BepInEx_win_x86_5.4.23.5"
$MonoWinHttp64  = Join-Path $ScriptDir "winhttp.dll"
$MonoWinHttp32  = Join-Path $MonoBepInEx32 "winhttp.dll"
$MonoDoorstop   = Join-Path $ScriptDir "doorstop_config.ini"

# --- Source paths (IL2CPP x86) ---
$IL2CPPRoot32      = Join-Path $ScriptDir "BepInEx-Unity.IL2CPP-win-x86-6.0.0-be.755+3fab71a"

# --- Source paths (IL2CPP x64) ---
$IL2CPPRoot64      = Join-Path $ScriptDir "BepInEx-Unity.IL2CPP-win-x64-6.0.0-be.755+3fab71a"

# Will be set after architecture detection
$IL2CPPRoot        = $null
$IL2CPPBepInEx     = $null
$IL2CPPWinHttp     = $null
$IL2CPPDoorstop    = $null
$IL2CPPDotnet      = $null
$IL2CPPDoorstopVer = $null

Write-Header

# --- Check source folders ---
if (-not (Test-Path $MonoBepInEx64)) {
    Write-Host "[ERROR] Missing BepInEx (Mono x64) folder!" -ForegroundColor Red; exit 1
}
if (-not (Test-Path $MonoBepInEx32)) {
    Write-Host "[ERROR] Missing BepInEx_win_x86 (Mono x32) folder!" -ForegroundColor Red; exit 1
}
if ((-not (Test-Path $IL2CPPRoot32)) -and (-not (Test-Path $IL2CPPRoot64))) {
    Write-Host "[ERROR] Missing IL2CPP BepInEx folders (need x86 or x64)!" -ForegroundColor Red; exit 1
}

# --- Input ---
Write-Host "Enter game folder OR drag the game .exe file here:" -ForegroundColor Yellow
Write-Host "  Example folder : D:\game\LastStand" -ForegroundColor Gray
Write-Host "  Example .exe   : D:\game\LastStand\LastStand.exe" -ForegroundColor Gray
Write-Host ""
$rawInput = (Read-Host ">>> ").Trim().Trim('"').Trim("'").Trim()

# --- Resolve folder from .exe ---
if ($rawInput -match '\.exe$') {
    if (Test-Path -LiteralPath $rawInput) {
        $GameDir = Split-Path -Parent $rawInput
        Write-Host ""
        Write-Host "[INFO] .exe detected, using parent folder: $GameDir" -ForegroundColor Cyan
    } else {
        Write-Host "[ERROR] File not found: $rawInput" -ForegroundColor Red
        Read-Host "Press Enter to exit"; exit 1
    }
} else {
    $GameDir = $rawInput
}

if (-not (Test-Path -LiteralPath $GameDir)) {
    Write-Host "[ERROR] Path not found: $GameDir" -ForegroundColor Red
    Read-Host "Press Enter to exit"; exit 1
}

# --- Detect IL2CPP vs Mono ---
$isIL2CPP = Is-IL2CPP -GameDir $GameDir
if ($isIL2CPP) {
    Write-Host ""
    Write-Host "[OK] Detected: IL2CPP game (GameAssembly.dll found)" -ForegroundColor Magenta
} else {
    Write-Host ""
    Write-Host "[OK] Detected: Mono game" -ForegroundColor Green
}

# --- Find main EXE ---
$exeFiles = Get-ChildItem -LiteralPath $GameDir -Filter "*.exe" |
            Where-Object { $_.Name -notmatch "Crash|Handler|UnityCrashHandler|helper|setup|install|unins" }

if ($exeFiles.Count -eq 0) {
    Write-Host "[ERROR] No .exe found in: $GameDir" -ForegroundColor Red
    Read-Host "Press Enter to exit"; exit 1
}

$gameExe = $exeFiles[0].FullName
Write-Host "[OK] Game EXE : $($exeFiles[0].Name)" -ForegroundColor Green

# --- Detect architecture ---
$arch = Get-ExeArchitecture -ExePath $gameExe
Write-Host "[OK] Architecture: $arch" -ForegroundColor Cyan

if ($arch -eq "unknown") {
    Write-Host ""
    Write-Host "[WARN] Cannot auto-detect architecture." -ForegroundColor Yellow
    Write-Host "  [1] x64 (64-bit) - most common"
    Write-Host "  [2] x86 (32-bit)"
    $choice = Read-Host "Choose (1/2)"
    if ($choice -eq "2") { $arch = "x86" } else { $arch = "x64" }
}

# --- Resolve IL2CPP root based on architecture ---
if ($arch -eq "x86") {
    $IL2CPPRoot = $IL2CPPRoot32
} else {
    # Prefer x64, fallback to x86 if x64 not available
    if (Test-Path $IL2CPPRoot64) { $IL2CPPRoot = $IL2CPPRoot64 }
    elseif (Test-Path $IL2CPPRoot32) {
        Write-Host "[WARN] IL2CPP x64 folder not found, falling back to x86 (may not work!)" -ForegroundColor Yellow
        $IL2CPPRoot = $IL2CPPRoot32
    } else {
        Write-Host "[ERROR] No IL2CPP folder available!" -ForegroundColor Red
        Read-Host "Press Enter to exit"; exit 1
    }
}
$IL2CPPBepInEx     = Join-Path $IL2CPPRoot "BepInEx"
$IL2CPPWinHttp     = Join-Path $IL2CPPRoot "winhttp.dll"
$IL2CPPDoorstop    = Join-Path $IL2CPPRoot "doorstop_config.ini"
$IL2CPPDotnet      = Join-Path $IL2CPPRoot "dotnet"
$IL2CPPDoorstopVer = Join-Path $IL2CPPRoot ".doorstop_version"
if ($isIL2CPP) {
    Write-Host "[OK] IL2CPP source: $(Split-Path $IL2CPPRoot -Leaf)" -ForegroundColor Cyan
}

# --- Source language ---
Write-Host ""
Write-Host "Original language of this game?" -ForegroundColor Yellow
Write-Host "  [1] English (en) - default"
Write-Host "  [2] Japanese (ja)"
Write-Host "  [3] Other (type manually)"
$langChoice = Read-Host "Choose (1/2/3)"
switch ($langChoice) {
    "2" { $fromLang = "ja" }
    "3" {
        $fromLang = Read-Host "Enter language code (e.g. zh, ko, th)"
        if ([string]::IsNullOrWhiteSpace($fromLang)) { $fromLang = "en" }
    }
    default { $fromLang = "en" }
}

Write-Host ""
Write-Host "Installing ($( if($isIL2CPP){'IL2CPP'} else {'Mono'} ) / $arch)..." -ForegroundColor Cyan

# ============================================================
# IL2CPP Installation
# ============================================================
if ($isIL2CPP) {
    # 1. Copy BepInEx folder
    Write-Host "  [1/5] Copying BepInEx (IL2CPP)..." -ForegroundColor White
    Copy-Item -LiteralPath $IL2CPPBepInEx -Destination $GameDir -Recurse -Force

    # 2. Copy winhttp.dll (IL2CPP only has one universal version)
    Write-Host "  [2/5] Copying winhttp.dll (IL2CPP)..." -ForegroundColor White
    Copy-Item -LiteralPath $IL2CPPWinHttp -Destination $GameDir -Force

    # 3. Copy doorstop_config.ini
    Write-Host "  [3/5] Copying doorstop_config.ini (IL2CPP)..." -ForegroundColor White
    Copy-Item -LiteralPath $IL2CPPDoorstop -Destination $GameDir -Force

    # 4. Copy dotnet folder (required by IL2CPP BepInEx 6)
    Write-Host "  [4/5] Copying dotnet runtime folder..." -ForegroundColor White
    if (Test-Path -LiteralPath $IL2CPPDotnet) {
        Copy-Item -LiteralPath $IL2CPPDotnet -Destination $GameDir -Recurse -Force
    }

    # 5. Copy .doorstop_version
    Write-Host "  [5/5] Copying .doorstop_version..." -ForegroundColor White
    if (Test-Path -LiteralPath $IL2CPPDoorstopVer) {
        Copy-Item -LiteralPath $IL2CPPDoorstopVer -Destination $GameDir -Force
    }

    # Copy config and translation files from Mono BepInEx (shared)
    $destConfig = Join-Path $GameDir "BepInEx\config"
    if (-not (Test-Path -LiteralPath $destConfig)) { New-Item -ItemType Directory -Path $destConfig -Force | Out-Null }

    $srcConfig = Join-Path $MonoBepInEx64 "config\AutoTranslatorConfig.ini"
    if (Test-Path -LiteralPath $srcConfig) {
        Copy-Item -LiteralPath $srcConfig -Destination $destConfig -Force
    }

    # Copy plugins (XUnity) - enumerate items to avoid LiteralPath + wildcard issue
    $srcPlugins = Join-Path $MonoBepInEx64 "plugins"
    $destPlugins = Join-Path $GameDir "BepInEx\plugins"
    if (Test-Path -LiteralPath $srcPlugins) {
        if (-not (Test-Path -LiteralPath $destPlugins)) { New-Item -ItemType Directory -Path $destPlugins -Force | Out-Null }
        Get-ChildItem -LiteralPath $srcPlugins | ForEach-Object {
            Copy-Item -LiteralPath $_.FullName -Destination $destPlugins -Recurse -Force
        }
        Write-Host "        -> Plugins copied: $(( Get-ChildItem -LiteralPath $destPlugins ).Count) items" -ForegroundColor Gray
    } else {
        Write-Host "[WARN] No plugins folder found in template!" -ForegroundColor Yellow
    }

    # Copy Translation folder
    $srcTrans = Join-Path $MonoBepInEx64 "Translation"
    if (Test-Path -LiteralPath $srcTrans) {
        Copy-Item -LiteralPath $srcTrans -Destination (Join-Path $GameDir "BepInEx") -Recurse -Force
        Write-Host "        -> Translation folder copied." -ForegroundColor Gray
    }

# ============================================================
# Mono Installation
# ============================================================
} else {
    # 1. Copy BepInEx folder (always use x64 base for plugins/config)
    Write-Host "  [1/4] Copying BepInEx (Mono)..." -ForegroundColor White
    Copy-Item -LiteralPath $MonoBepInEx64 -Destination $GameDir -Recurse -Force

    # 2. Copy correct winhttp.dll
    Write-Host "  [2/4] Copying winhttp.dll ($arch)..." -ForegroundColor White
    if ($arch -eq "x86") {
        if (Test-Path -LiteralPath $MonoWinHttp32) {
            Copy-Item -LiteralPath $MonoWinHttp32 -Destination $GameDir -Force
            Write-Host "        -> x86 winhttp.dll copied." -ForegroundColor Gray
        } else {
            Write-Host "[WARN] x86 winhttp.dll not found at: $MonoWinHttp32" -ForegroundColor Yellow
        }
    } else {
        Copy-Item -LiteralPath $MonoWinHttp64 -Destination $GameDir -Force
        Write-Host "        -> x64 winhttp.dll copied." -ForegroundColor Gray
    }

    # 3. Copy doorstop_config.ini
    Write-Host "  [3/4] Copying doorstop_config.ini..." -ForegroundColor White
    Copy-Item -LiteralPath $MonoDoorstop -Destination $GameDir -Force

    # 4. Verify plugins were copied (BepInEx folder copy includes plugins)
    Write-Host "  [4/4] Verifying plugins..." -ForegroundColor White
    $monoPluginsDst = Join-Path $GameDir "BepInEx\plugins"
    $pluginCount = if (Test-Path -LiteralPath $monoPluginsDst) { (Get-ChildItem -LiteralPath $monoPluginsDst -Recurse -File).Count } else { 0 }
    if ($pluginCount -eq 0) {
        Write-Host "[WARN] Plugins folder is empty! Copying manually..." -ForegroundColor Yellow
        $srcPlugins = Join-Path $MonoBepInEx64 "plugins"
        if (Test-Path -LiteralPath $srcPlugins) {
            if (-not (Test-Path -LiteralPath $monoPluginsDst)) { New-Item -ItemType Directory -Path $monoPluginsDst -Force | Out-Null }
            Get-ChildItem -LiteralPath $srcPlugins | ForEach-Object {
                Copy-Item -LiteralPath $_.FullName -Destination $monoPluginsDst -Recurse -Force
            }
            Write-Host "        -> Done." -ForegroundColor Gray
        }
    } else {
        Write-Host "        -> $pluginCount plugin file(s) OK." -ForegroundColor Gray
    }
}

# --- Update FromLanguage in config ---
$configPath = Join-Path $GameDir "BepInEx\config\AutoTranslatorConfig.ini"
if (Test-Path -LiteralPath $configPath) {
    (Get-Content -LiteralPath $configPath -Raw) `
        -replace "(?m)^FromLanguage=.*", "FromLanguage=$fromLang" |
        Set-Content -LiteralPath $configPath -Encoding UTF8
    Write-Host "  [CONFIG] FromLanguage set to: $fromLang" -ForegroundColor Gray
}

# --- Done ---
Write-Host ""
Write-Host "============================================================" -ForegroundColor Green
Write-Host "   INSTALLATION COMPLETE!" -ForegroundColor Green
Write-Host "============================================================" -ForegroundColor Green
Write-Host ""
Write-Host "  Game path    : $GameDir" -ForegroundColor White
Write-Host "  Runtime      : $(if($isIL2CPP){'IL2CPP (BepInEx 6)'} else {'Mono (BepInEx 5)'})" -ForegroundColor White
Write-Host "  Architecture : $arch" -ForegroundColor White
Write-Host "  Translate    : $fromLang --> Vietnamese (vi)" -ForegroundColor White
Write-Host ""

if ($isIL2CPP) {
    Write-Host "IMPORTANT (IL2CPP):" -ForegroundColor Yellow
    Write-Host "  1. Launch the game ONCE to let BepInEx download IL2CPP runtime." -ForegroundColor Gray
    Write-Host "     (Requires internet connection on first launch)" -ForegroundColor Gray
    Write-Host "  2. Close and relaunch the game - translation will now work." -ForegroundColor Gray
    Write-Host "  3. If game crashes, check BepInEx\LogOutput.log for details." -ForegroundColor Gray
} else {
    Write-Host "Tips (Mono):" -ForegroundColor Yellow
    Write-Host "  - Launch game and wait a few seconds for translation to appear." -ForegroundColor Gray
    Write-Host "  - If game freezes, try FixRenderedTextSetting=0 in AutoTranslatorConfig.ini" -ForegroundColor Gray
}

Write-Host ""
Read-Host "Press Enter to exit"
