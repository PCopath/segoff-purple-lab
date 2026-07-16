# =====================================================================
#  BLUE TEAM — Windows tespit komutları (Faz 3). Yönetici PowerShell.
#  Her bloğu ayrı çalıştır, çıktının ekran görüntüsünü al → evidence/blue-windows/
# =====================================================================

Write-Host "`n=== 7.1 Şüpheli ağ bağlantıları (C2) ===" -ForegroundColor Cyan
Get-NetTCPConnection -State Established | Where-Object RemotePort -in 9001,4443,4444 |
    Select-Object LocalAddress,LocalPort,RemoteAddress,RemotePort,OwningProcess,
        @{n='Process';e={(Get-Process -Id $_.OwningProcess -ErrorAction SilentlyContinue).ProcessName}}

Write-Host "`n=== 7.2 Process ağacı (makro izi: EXCEL->explorer->powershell) ===" -ForegroundColor Cyan
Get-CimInstance Win32_Process |
    Select-Object ProcessId,ParentProcessId,Name,CommandLine |
    Where-Object { $_.Name -in "powershell.exe","explorer.exe","cmd.exe" } | Format-Table -Wrap

Write-Host "`n=== 7.3 PowerShell Script Block Log (Event 4104) ===" -ForegroundColor Cyan
Get-WinEvent -LogName "Microsoft-Windows-PowerShell/Operational" -MaxEvents 40 -ErrorAction SilentlyContinue |
    Where-Object Id -eq 4104 |
    Where-Object { $_.Message -match "TCPClient|IEX|Invoke-Expression|FromBase64|DownloadString" } |
    Select-Object TimeCreated,Id,@{n='Snippet';e={ ($_.Message -split "`n")[0] }} | Format-Table -Wrap

Write-Host "`n=== 7.4 Persistence (Scheduled Task + Run keys) ===" -ForegroundColor Cyan
Get-ScheduledTask | Where-Object {$_.TaskName -eq "MyLoginTask"} |
    Select-Object TaskName,State,@{n='Action';e={$_.Actions.Execute+' '+$_.Actions.Arguments}}
reg query "HKCU\Software\Microsoft\Windows\CurrentVersion\Run"
reg query "HKLM\Software\Microsoft\Windows\CurrentVersion\Run"

Write-Host "`n=== 7.5 Defender kapatıldı mı? (Event 5001/5007 + durum) ===" -ForegroundColor Cyan
Get-MpComputerStatus | Select-Object RealTimeProtectionEnabled,AntivirusEnabled,IsTamperProtected
Get-WinEvent -LogName "Microsoft-Windows-Windows Defender/Operational" -MaxEvents 30 -ErrorAction SilentlyContinue |
    Where-Object Id -in 5001,5007 | Select-Object TimeCreated,Id,LevelDisplayName | Format-Table

Write-Host "`nTespit taraması bitti. Sonuçların ekran görüntüsünü al." -ForegroundColor Green

# --- 7.6 Saldırıyı sonlandırma (dikkatli çalıştır — PID'i sen ver) ---
# Stop-Process -Id <meterpreter_pid> -Force
# Unregister-ScheduledTask -TaskName "MyLoginTask" -Confirm:$false
# reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v nc /f
# Set-MpPreference -DisableRealtimeMonitoring $false ; Start-MpScan -ScanType FullScan
