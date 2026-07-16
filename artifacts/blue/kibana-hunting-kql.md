# Kibana Discover — Threat Hunting KQL (8.A)

Kibana ☰ > Discover > veri görünümü `logs-*` (veya `winlogbeat-*`) > zaman aralığı = saldırı zamanı.
Her sorguyu sırayla çalıştır, **ekran görüntüsü al** → `evidence/blue-kibana/`.

```
# 1) Phishing makro (T1566.001) — LibreOffice'in powershell doğurması
winlog.event_id:1 and process.name:powershell.exe and process.parent.name:soffice.bin

# 2) Gizli / base64 PowerShell exec (T1059.001 + T1027)
process.name:powershell.exe and (process.command_line:*Hidden* or process.command_line:*EncodedCommand*)

# 3) C2 bağlantısı — reverse shell portları
destination.port:9001 or destination.port:4443 or destination.port:4444

# 4) Payload indirme (T1105)
process.command_line:*Invoke-WebRequest* or process.command_line:*DownloadString*

# 5) Scheduled Task persistence (T1053.005)
process.name:powershell.exe and process.command_line:*Register-ScheduledTask*

# 6) Defender kapatma (T1562.001)
process.command_line:*DisableRealtimeMonitoring*

# 7) Credential dumping
process.command_line:*hashdump* or event.action:*credential*
```

> Alan adları veri kaynağına göre değişebilir (Sysmon vs Elastic Defend). Sonuç boşsa alanı
> Discover'da "Available fields"tan doğrula: `process.parent.name` yerine `process.parent.executable`,
> `destination.port` yerine `network.destination.port` gibi varyantları dene.
