# Kibana Security Rules (8.B)

Kibana ☰ > Security > Rules > Detection rules (SIEM) > **Create new rule** > Custom query.
Aşağıdaki 3 kuralı oluştur (en az 1 zorunlu; 3'ü coverage'ı zenginleştirir).

---

## Kural 1 (ANA) — T1566.001 Phishing Spearphishing Attachment
| Alan | Değer |
|------|-------|
| Rule type | Custom query |
| Index | `logs-*`, `winlogbeat-*` (varsayılan) |
| Query | `winlog.event_id: 1 and process.name: powershell.exe and process.parent.name: soffice.bin` |
| Name | `T1566.001 - Phishing Spearphishing Attachment` |
| Description | `Deteção de macro maliciosa: soffice.bin (LibreOffice) cria powershell.exe` |
| Severity | High · Risk score 73 |
| MITRE | Initial Access (TA0001) → Phishing (T1566) → Spearphishing Attachment (T1566.001) |
| Schedule | Runs every 5m, look-back 5m |

## Kural 2 — T1053.005 Scheduled Task Persistence
| Alan | Değer |
|------|-------|
| Query | `process.name: powershell.exe and process.command_line: *Register-ScheduledTask*` |
| Name | `T1053.005 - Scheduled Task Persistence` |
| Severity | Medium · Risk score 55 |
| MITRE | Persistence (TA0003) → Scheduled Task/Job (T1053) → Scheduled Task (T1053.005) |

## Kural 3 — T1562.001 Defender Disabled
| Alan | Değer |
|------|-------|
| Query | `process.command_line: *Set-MpPreference* and process.command_line: *DisableRealtimeMonitoring*` |
| Name | `T1562.001 - Impair Defenses (Defender disabled)` |
| Severity | High · Risk score 70 |
| MITRE | Defense Evasion (TA0005) → Impair Defenses (T1562) → Disable/Modify Tools (T1562.001) |

---

### Doğrulama
1. Her kuralı **Enable** et.
2. Saldırıyı tekrar çalıştır → **Security > Alerts**'te tetiklenen alert'leri gör → ekran görüntüsü.
3. **Security > Rules > MITRE ATT&CK Coverage** → 3 farklı Tactic'in "Enabled" göründüğü ekran.

> Not: İstersen kuralları oluşturduktan sonra **Rules > Export** ile `.ndjson` alıp bu klasöre
> koyabilirsin (`rules-export.ndjson`) — raporda "kurallar taşınabilir" kanıtı olur.
