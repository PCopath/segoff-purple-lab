# Kibana Discover — Threat Hunting KQL (8.A)

Kibana ☰ > Discover > veri görünümü `logs-*` (veya `winlogbeat-*`) > zaman aralığı = saldırı zamanı.
Her sorguyu sırayla çalıştır, **ekran görüntüsü al** → `evidence/blue-kibana/`.

```
# ✅ CANLI DOĞRULANMIŞ SORGULAR (2026-07-16, logs-* data view, ECS alanları):

# 1) Phishing makro (T1566.001) — LibreOffice'in powershell doğurması   [17 sonuç]
process.parent.name : "soffice.bin" and process.name : "powershell.exe"

# 2) PowerShell cradle (T1059.001 + T1105) — indir-çalıştır   [84 sonuç]
process.command_line : *DownloadString*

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
