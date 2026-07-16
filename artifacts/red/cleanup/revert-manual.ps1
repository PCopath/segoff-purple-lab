# =====================================================================
#  Manuel geri alma (Faz 5, Yol 2) — "snapshot yoksa" senaryosu.
#  Yönetici PowerShell (kurban VM). Snapshot revert varsa onu tercih et.
# =====================================================================

# 1) Persistence kaldır
Unregister-ScheduledTask -TaskName "MyLoginTask" -Confirm:$false -ErrorAction SilentlyContinue
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v nc /f 2>$null
Remove-NetFirewallRule -DisplayName "Allow nc" -ErrorAction SilentlyContinue

# 2) İndirilen zararlıları sil
Remove-Item reverse.exe, nc.exe, abc.ps1 -Force -ErrorAction SilentlyContinue

# 3) Defender'ı tekrar aç + tam tarama
Set-MpPreference -DisableRealtimeMonitoring $false
Start-MpScan -ScanType FullScan

Write-Host "Manuel temizlik tamam. Saldırgan tarafında: meterpreter > exit" -ForegroundColor Green
