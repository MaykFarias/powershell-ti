# ================================
# Relatório de Diagnóstico de TI
# Autor: Mayk Farias
# ================================

$data = Get-Date -Format "dd/MM/yyyy HH:mm"
$pc   = $env:COMPUTERNAME
$user = $env:USERNAME

Write-Host "================================" -ForegroundColor Cyan
Write-Host "   RELATÓRIO DE DIAGNÓSTICO TI  " -ForegroundColor Cyan
Write-Host "================================" -ForegroundColor Cyan
Write-Host "Data:    $data"
Write-Host "Máquina: $pc"
Write-Host "Usuário: $user"

# --- MEMÓRIA RAM ---
Write-Host "`n--- MEMÓRIA RAM ---" -ForegroundColor Yellow
$ram      = Get-CimInstance Win32_OperatingSystem
$total    = [math]::Round($ram.TotalVisibleMemorySize / 1MB, 2)
$livre    = [math]::Round($ram.FreePhysicalMemory / 1MB, 2)
$usada    = [math]::Round($total - $livre, 2)
$cor      = if ($livre -lt 1) { "Red" } else { "Green" }
Write-Host "Total: $total GB"
Write-Host "Usada: $usada GB"
Write-Host "Livre: $livre GB" -ForegroundColor $cor

# --- TOP 5 PROCESSOS ---
Write-Host "`n--- TOP 5 PROCESSOS (CPU) ---" -ForegroundColor Yellow
Get-Process | Sort-Object CPU -Descending | 
    Select-Object Name, 
        @{N="CPU(s)"; E={[math]::Round($_.CPU, 1)}},
        @{N="RAM(MB)"; E={[math]::Round($_.WorkingSet/1MB, 1)}} -First 5 | 
    Format-Table -AutoSize

# --- SERVIÇOS CRÍTICOS ---
Write-Host "--- SERVIÇOS CRÍTICOS ---" -ForegroundColor Yellow
$servicos = @("Spooler", "WinDefend", "wuauserv", "LanmanServer")
foreach ($s in $servicos) {
    $svc = Get-Service -Name $s -ErrorAction SilentlyContinue
    $cor = if ($svc.Status -eq "Running") { "Green" } else { "Red" }
    Write-Host "$($svc.DisplayName): $($svc.Status)" -ForegroundColor $cor
}

# --- CONEXÃO COM INTERNET ---
Write-Host "`n--- CONEXÃO COM INTERNET ---" -ForegroundColor Yellow
$ping = Test-NetConnection google.com -WarningAction SilentlyContinue
if ($ping.PingSucceeded) {
    Write-Host "Internet: OK ($($ping.PingReplyDetails.RoundtripTime)ms)" -ForegroundColor Green
} else {
    Write-Host "Internet: SEM CONEXÃO" -ForegroundColor Red
}

Write-Host "`n================================" -ForegroundColor Cyan
Write-Host "    Relatório concluído!" -ForegroundColor Cyan
Write-Host "================================" -ForegroundColor Cyan