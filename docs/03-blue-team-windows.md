# 03 — BLUE TEAM: Windows tarafında tespit (Faz 3)

**Rapor bölümü:** *Deteção no Windows*. Hocanın isteği: Windows'un yerel araçlarıyla izi avla,
**birden fazla yol varsa hepsini** anlat, ve **saldırıyı nasıl sonlandıracağını** göster.

> Hazır komut dosyası: `artifacts/blue/windows-detection.ps1` (yönetici PowerShell'de çalıştır).
> Kanıt: `evidence/blue-windows/`. Her tespitin ekran görüntüsü = "iz avının kanıtı".

---

## 7.1 — Şüpheli ağ bağlantıları (C2 tespiti)
```powershell
Get-NetTCPConnection -State Established | Where-Object RemotePort -in 9001,4443,4444
netstat -ano | findstr "9001 4443 4444"     # PID al
Get-Process -Id <PID>                        # hangi süreç?
```
`notepad.exe` / `explorer.exe`'nin dışarı **9001**'e bağlanması = klasik Meterpreter izi.
**Kanıt:** `evidence/blue-windows/71-netstat-9001.png`

## 7.2 — Process ağacı (makro izi)
```powershell
Get-CimInstance Win32_Process | Select ProcessId,ParentProcessId,Name,CommandLine |
  Where-Object { $_.Name -in "powershell.exe","explorer.exe" }
```
Event Viewer > Security > **Event ID 4688** (veya Sysmon **Event ID 1**):
`soffice.bin → powershell.exe` zinciri = LibreOffice makro yürütmesi (Office olsaydı `EXCEL.EXE → ...`).
`powershell.exe` komut satırında **`-EncodedCommand`** (base64) = ek kırmızı bayrak.
**Kanıt:** `evidence/blue-windows/72-process-tree-4688.png`

## 7.3 — PowerShell log analizi
Event Viewer > Applications and Services Logs > Microsoft > Windows > **PowerShell/Operational**:
- **Event ID 4104** (Script Block Logging): obfuscated bloklar → `TCPClient`, `iex`, `base64` = kırmızı bayrak.
- **Event ID 4103**: modül/pipeline yürütme.
**Kanıt:** `evidence/blue-windows/73-ps-4104.png`

## 7.4 — Persistence tespiti
```powershell
Get-ScheduledTask | Where-Object {$_.TaskName -eq "MyLoginTask"}
schtasks /query /fo LIST /v | findstr /i "MyLoginTask powershell"
reg query "HKCU\Software\Microsoft\Windows\CurrentVersion\Run"
reg query "HKLM\Software\Microsoft\Windows\CurrentVersion\Run"
# Sysinternals Autoruns GUI ile hepsini birden gör
```
**Kanıt:** `evidence/blue-windows/74-scheduledtask-runkey.png`

## 7.5 — Defender'ın kapatıldığını tespit
Event Viewer > Microsoft > Windows > **Windows Defender > Operational**:
- **Event ID 5001** = Real-time protection disabled.
- **Event ID 5007** = ayar değişikliği (`Set-MpPreference`).
```powershell
Get-MpComputerStatus | Select RealTimeProtectionEnabled   # False → saldırgan kapatmış
```
**Kanıt:** `evidence/blue-windows/75-defender-5001.png`

## 7.6 — Saldırıyı sonlandırma (hocanın "como o anular" isteği)
```powershell
# 1. C2 sürecini öldür
Stop-Process -Id <meterpreter_pid> -Force
# 2. Persistence kaldır
Unregister-ScheduledTask -TaskName "MyLoginTask" -Confirm:$false
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v nc /f
# 3. Defender geri aç + tam tarama
Set-MpPreference -DisableRealtimeMonitoring $false
Start-MpScan -ScanType FullScan
# 4. Zararlı dosyaları sil; gerekiyorsa ağdan izole et
```
**Kanıt:** `evidence/blue-windows/76-remediation.png`

---
## ✅ Faz 3 çıkış kriteri
Her alt başlık (7.1–7.6) için en az bir ekran görüntüsü + rapora "hangi araç, ne buldu, hangi MITRE" notu.
