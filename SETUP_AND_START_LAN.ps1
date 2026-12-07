# ==============================================================================
# IT ASSET MANAGEMENT SYSTEM - KHOI CHAY MAY CHU LAN / OFFLINE (KHONG CAN POSTGRESQL)
# ==============================================================================
$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

Write-Host "==================================================================" -ForegroundColor Cyan
Write-Host "   IT ASSET MANAGEMENT - MAY CHU OFFLINE & ON LAN (ZERO CONFIG)   " -ForegroundColor Cyan
Write-Host "==================================================================" -ForegroundColor Cyan
Write-Host ""

$ProjectRoot = $PSScriptRoot
Set-Location $ProjectRoot
$env:PATH = "C:\Program Files\nodejs;$env:PATH"

# 1. Mo Windows Firewall cong 3000 & 4000 (neu co quyen Admin)
$ErrorActionPreference = "Continue"
& netsh advfirewall firewall delete rule name="ITAM_LAN_API_4000" >$null 2>&1
& netsh advfirewall firewall delete rule name="ITAM_LAN_WEB_3000" >$null 2>&1
& netsh advfirewall firewall add rule name="ITAM_LAN_API_4000" dir=in action=allow protocol=TCP localport=4000 profile=any >$null 2>&1
if ($LASTEXITCODE -eq 0) {
    & netsh advfirewall firewall add rule name="ITAM_LAN_WEB_3000" dir=in action=allow protocol=TCP localport=3000 profile=any >$null 2>&1
    Write-Host "[OK] Da mo Windows Firewall cong 3000 & 4000 cho mang LAN!" -ForegroundColor Green
} else {
    Write-Host "[Thong bao] Dang chay che do khong Admin (Dùng Offline 100% binh thuong)." -ForegroundColor Yellow
}
$ErrorActionPreference = "Stop"

# 2. Cai thu vien & Build neu can
if (-not (Test-Path (Join-Path $ProjectRoot "node_modules\@electric-sql\pglite"))) {
    Write-Host "[...] Dang cai dat thu vien va Co so du lieu nhung (1 lan duy nhat)..." -ForegroundColor Yellow
    & npm.cmd install
    & npm.cmd run db:generate
}

Remove-Item (Join-Path $ProjectRoot "packages\shared\tsconfig.tsbuildinfo") -Force -ErrorAction SilentlyContinue
if (-not (Test-Path (Join-Path $ProjectRoot "apps\api\dist\server.js")) -or -not (Test-Path (Join-Path $ProjectRoot "apps\web\dist\index.html"))) {
    Write-Host "[...] Dang bien dich he thong..." -ForegroundColor Yellow
    & npm.cmd run build
}

# 3. Tat tien trinh cu chiem cong 4000 / 3000
foreach ($port in @(4000, 3000)) {
    $Conns = Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue
    if ($Conns) {
        foreach ($c in $Conns) {
            if ($c.OwningProcess -gt 4) {
                Stop-Process -Id $c.OwningProcess -Force -ErrorAction SilentlyContinue
            }
        }
    }
}

$DetectedIP = (Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.IPAddress -notmatch "^(127\.|169\.254\.)" -and $_.InterfaceAlias -notmatch "vEthernet|WSL|Docker|VMware|VirtualBox|Loopback" } | Select-Object -First 1).IPAddress
if (-not $DetectedIP) { $DetectedIP = "127.0.0.1" }
$HostName = $env:COMPUTERNAME

# 4. Khoi chay May chu tich hop CSDL Nhung (Khong can cai PostgreSQL!)
Write-Host "[...] Dang bat May chu & CSDL Nhung (Cong 3000 & 4000)..." -ForegroundColor Cyan
Start-Process -FilePath "cmd.exe" -WorkingDirectory $ProjectRoot -ArgumentList "/k title ITAM_SERVER_3000_4000 && set ITAM_EMBEDDED_MODE=true && npm.cmd run start:api"

for ($i = 0; $i -lt 20; $i++) {
    Start-Sleep -Seconds 1
    try {
        $Health = Invoke-RestMethod -Uri "http://127.0.0.1:4000/api/health" -TimeoutSec 2 -ErrorAction Stop
        if ($Health.success) { break }
    } catch {}
}

Write-Host ""
Write-Host "==================================================================" -ForegroundColor Green
Write-Host "   HE THONG SAN SANG (OFFLINE & MANG LAN CONG TY)!                " -ForegroundColor Green
Write-Host "==================================================================" -ForegroundColor Green
Write-Host " - Tren may nay (Offline)  : http://localhost:3000" -ForegroundColor White
Write-Host " - Gui cho dong nghiep LAN : http://${DetectedIP}:3000  (hoac http://${HostName}:3000)" -ForegroundColor Yellow
Write-Host "==================================================================" -ForegroundColor Green

Start-Process "http://localhost:3000"
