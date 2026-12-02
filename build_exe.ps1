$ErrorActionPreference = "Stop"

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host "  FlexASIO-RS + FlexASIO GUI - Build va Dong Goi 1 File EXE" -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host ""

# 1. Kiem tra Windows 10 21H1 (Build 19043) tro len
$build = [System.Environment]::OSVersion.Version.Build
if ($build -lt 19043) {
    Write-Host "[LOI] Can Windows 10 21H1 (Build 19043) tro len. Build hien tai: $build" -ForegroundColor Red
    exit 1
}
Write-Host "[OK] Windows Build: $build" -ForegroundColor Green

# 2. Bo sung Cargo vao PATH
$cargoBin = Join-Path $env:USERPROFILE ".cargo\bin"
if ((Test-Path $cargoBin) -and ($env:PATH -notlike "*$cargoBin*")) {
    $env:PATH = "$cargoBin;$env:PATH"
}

# 3. Kiem tra Rust (cargo)
if (-not (Get-Command cargo -ErrorAction SilentlyContinue)) {
    Write-Host "[THIEU] Chua cai Rust (cargo)." -ForegroundColor Yellow
    if (Get-Command winget -ErrorAction SilentlyContinue) {
        $ans = Read-Host "Ban co muon tu dong cai Rust qua winget ngay bay gio khong? (Y/N)"
        if ($ans -match "^[Yy]") {
            winget install -e --id Rustlang.Rustup --accept-package-agreements --accept-source-agreements
            $env:PATH = "$cargoBin;$env:PATH"
        }
    }
    if (-not (Get-Command cargo -ErrorAction SilentlyContinue)) {
        Write-Host "Hay tai va cai Rust tai: https://win.rustup.rs/x86_64 roi chay lai BUILD_EXE.bat." -ForegroundColor Yellow
        exit 1
    }
}
Write-Host "[OK] Da tim thay: $(cargo --version)" -ForegroundColor Green

# 4. Kiem tra Visual Studio C++ Build Tools (MSVC)
$vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
$hasMsvc = $false
if (Get-Command link.exe -ErrorAction SilentlyContinue) {
    $hasMsvc = $true
} elseif (Test-Path $vswhere) {
    $vsPath = & $vswhere -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
    if ($vsPath) {
        $hasMsvc = $true
    }
}
if (-not $hasMsvc) {
    Write-Host "[CANH BAO] Khong tim thay Visual Studio C++ Build Tools (MSVC)." -ForegroundColor Yellow
    if (Get-Command winget -ErrorAction SilentlyContinue) {
        $ans = Read-Host "Ban co muon cai tu dong Visual Studio Build Tools C++ qua winget khong? (Y/N)"
        if ($ans -match "^[Yy]") {
            winget install -e --id Microsoft.VisualStudio.2022.BuildTools --override "--quiet --wait --norestart --add Microsoft.VisualStudio.Workload.VCTools --includeRecommended" --accept-package-agreements --accept-source-agreements
        }
    }
}

Set-Location $PSScriptRoot

# 5. Buoc 1: Bien dich Driver DLL (flexasio_rs.dll)
Write-Host ""
Write-Host "[1/3] Dang bien dich ASIO Driver DLL (flexasio_rs.dll)..." -ForegroundColor Cyan
& cargo build --release -p flexasio_rs
if ($LASTEXITCODE -ne 0) {
    Write-Host "[LOI] Bien dich flexasio_rs.dll that bai!" -ForegroundColor Red
    exit 1
}

# 6. Buoc 2: Bien dich Giao dien dieu khien (FlexASIOGUI.exe)
Write-Host ""
Write-Host "[2/3] Dang bien dich FlexASIO GUI (FlexASIOGUI.exe)..." -ForegroundColor Cyan
& cargo build --release -p flexasio-gui
if ($LASTEXITCODE -ne 0) {
    Write-Host "[LOI] Bien dich FlexASIOGUI.exe that bai!" -ForegroundColor Red
    exit 1
}

# 7. Buoc 3: Nhung ca DLL + GUI va dong goi thanh 1 file cai dat FlexASIO-RS-Setup.exe
Write-Host ""
Write-Host "[3/3] Dang dong goi thanh bo cai tron bo FlexASIO-RS-Setup.exe..." -ForegroundColor Cyan
& cargo build --release -p flexasio_setup
if ($LASTEXITCODE -ne 0) {
    Write-Host "[LOI] Dong goi FlexASIO-RS-Setup.exe that bai!" -ForegroundColor Red
    exit 1
}

$distDir = Join-Path $PSScriptRoot "dist"
New-Item -ItemType Directory -Force -Path $distDir | Out-Null

$exeDst = Join-Path $distDir "FlexASIO-RS-Setup.exe"
Copy-Item -Force (Join-Path $PSScriptRoot "target\release\FlexASIO-RS-Setup.exe") $exeDst
Copy-Item -Force (Join-Path $PSScriptRoot "target\release\flexasio_rs.dll") (Join-Path $distDir "flexasio_rs.dll")
Copy-Item -Force (Join-Path $PSScriptRoot "target\release\FlexASIOGUI.exe") (Join-Path $distDir "FlexASIOGUI.exe")

Write-Host ""
Write-Host "==========================================================" -ForegroundColor Green
Write-Host "  THANH CONG! Bo cai dat tron bo .EXE da san sang:" -ForegroundColor Green
Write-Host "  $exeDst" -ForegroundColor White
Write-Host "==========================================================" -ForegroundColor Green
Write-Host "File nay da nhung san ca Driver (flexasio_rs.dll) va GUI (FlexASIOGUI.exe)." -ForegroundColor Yellow
Write-Host "Ban co the gui rieng file FlexASIO-RS-Setup.exe sang bat ky may Win 10 21H1+ nao!" -ForegroundColor Yellow

Start-Process explorer.exe $distDir
