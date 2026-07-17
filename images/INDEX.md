# Evidence Index — screenshots in project (Cyber Kill Chain) order

All screenshots are renamed `NN-english-name.png` and ordered to match the flow of the
engagement: **Red Team (attack) → Blue Team on Windows → Blue Team on Kibana → Remediation**.
"Report Fig." is the figure number the image carries in `report/SegOff_Purple_Report.docx`
(— = kept as evidence but not embedded in the report).

Naming/order is fixed; the report build (`prep_images.py`) references these filenames directly.

## 🔴 Red Team — §3.1 C2 listener & payload
| # / file | What it shows | Report Fig. | MITRE / phase |
|---|---|---|---|
| `01-attacker-c2-listener` | Kali opens the netcat listener `nc -lvnp 4443` — the first-stage C2 waiting for the reverse shell. | **Fig 3** | T1071 · C2 |

## 🔴 §3.2 Weaponization — the LibreOffice macro
| # / file | What it shows | Report Fig. | MITRE / phase |
|---|---|---|---|
| `02-weaponization-macro-event-binding` | LibreOffice **Tools → Customize → Events**: "Open Document" bound to `Standard.Module1.OnOpen`, **Save In = Security Checklist.ods** — proves the document is weaponized and the trigger travels with the file. | — | Weaponization |
| `03-weaponization-old-macro-deprecated` | ⚠️ The **old, non-working** macro (`Shell()` + long base64 `-EncodedCommand`). Kept only to document the debugging story; superseded by the `WScript.Shell` cradle. | — | (deprecated) |

## 🔴 §3.3 Delivery — GoPhish phishing campaign
| # / file | What it shows | Report Fig. | MITRE / phase |
|---|---|---|---|
| `04-gophish-attachment-blocked-by-gmail` | GoPhish **Error Sending Email** — Gmail rejects the weaponized `.ods` attachment with `552 5.7.0 … potential security issue`. Real mail-provider defence against attachment phishing. | **Fig 4** | **T1566.001** (blocked) |
| `05-gophish-email-received-tempmail` | The disposable **temp-mail** inbox on the victim, showing the phishing e-mail arriving from the operator's own Gmail. | — | T1566.002 · Delivery |
| `06-gophish-phishing-email-opened` | The phishing e-mail opened on the victim ("Complete the IT Security Checklist", **Open the Security Checklist** button). | **Fig 5** | T1566.002 · Delivery |
| `07-gophish-landing-page-clicked` | Victim clicked the link → the **educational landing page** served from Kali `192.168.4.155` (awareness, no credential capture). | **Fig 6** | T1566.002 · Delivery |
| `08-gophish-dashboard-email-sent` | GoPhish dashboard right after launch — **Email Sent = 1** (link campaign delivered successfully). | — | Delivery |
| `09-gophish-dashboard-funnel` | GoPhish dashboard full funnel — **Email Sent 1 / Opened 1 / Clicked 1** with the click timestamp. | **Fig 7** | T1566.001/.002 |

## 🔴 §3.4 Initial Access — opening the malicious document
| # / file | What it shows | Report Fig. | MITRE / phase |
|---|---|---|---|
| `10-initial-access-enable-macros-prompt` | LibreOffice **Security Warning — Enable / Disable Macros**: the user-execution moment. | **Fig 8** | **T1204.002** |
| `11-initial-access-reverse-shell` | Kali `nc`: **connect from 192.168.4.153 + `PS>`** prompt — initial access achieved. | **Fig 9** | T1566.001 · initial access |
| `12-initial-access-whoami` | Inside the shell: `whoami` → `desktop-marie3n\test`. | — | recon |
| `13-initial-access-recon` | `whoami` + `hostname` + `ipconfig` (192.168.4.153) — fuller recon of the foothold. | **Fig 10** | Discovery |

## 🔴 §3.5 Antivirus evasion (Defender detects the raw payload)
| # / file | What it shows | Report Fig. | MITRE / phase |
|---|---|---|---|
| `14-msf-handler-9001` | Kali `msfconsole` `multi/handler` started on port 9001 (Meterpreter listener). | — | C2 setup |
| `15-payload-download-attempt` | Victim PS: `Invoke-WebRequest reverse.exe` + `Start-Process` — attempt to stage the Meterpreter exe. | — | T1105 |
| `16-defender-threats-found` | Windows Security notification: **"Threats found"**. | — | AV detection |
| `17-defender-threat-quarantined` | Protection history: **threat blocked + quarantined (Severe)**. | — | AV detection |
| `18-defender-signature-detection` | Detail: **`Trojan:Win64/Meterpreter.AMTB`** quarantined (`…\Temp\reverse.exe`) — signature engine. | **Fig 11** | T1027 (evasion motive) |
| `19-defender-behavioral-detection` | Detail: **`Behavior:Win32/Meterpreter.gen!A`** removed (powershell pid) — behavioural engine. Second detection layer. | — | AV behavioural |

## 🔴 §3.6 Meterpreter & privilege escalation (Defender disabled to show full chain)
| # / file | What it shows | Report Fig. | MITRE / phase |
|---|---|---|---|
| `20-meterpreter-session-opened` | msfconsole: **Meterpreter session 1 opened** on 9001. | **Fig 12** | Installation / C2 |
| `21-meterpreter-sysinfo` | `sysinfo` (DESKTOP-MARIE3N, Win10 19045). | — | Discovery |
| `22-meterpreter-getuid` | `getuid` → DESKTOP-MARIE3N\test. | — | Discovery |
| `23-meterpreter-getprivs` | `getprivs` (SeDebug / SeImpersonate …) — privileges enabling getsystem. | — | Priv-esc recon |
| `24-getsystem-and-hashdump` | **`getsystem` → NT AUTHORITY\SYSTEM** then **`hashdump`** (SAM NTLM hashes). | **Fig 13** | **T1055 + T1003.002** |

## 🔴 §3.7 Credential access (offline cracking)
| # / file | What it shows | Report Fig. | MITRE / phase |
|---|---|---|---|
| `25-hash-saved-to-file` | The captured NTLM hash written to `hash.txt` for cracking. | — | prep |
| `26-john-cracks-hash` | `john --format=NT … rockyou.txt` cracks it: **`test` → `test`**. | — | **T1003.002** |
| `27-john-show-cracked` | `john --show` → `test:test` (1 cracked, 0 left). | **Fig 14** | Credential Access |

## 🔴 §3.8 Persistence
| # / file | What it shows | Report Fig. | MITRE / phase |
|---|---|---|---|
| `28-persistence-shell-to-powershell` | `meterpreter > shell` → PowerShell, preparing the scheduled-task command. | — | Persistence |
| `29-persistence-scheduled-task-created` | `Register-ScheduledTask` → **MyLoginTask, State Ready** (runs `sh.ps1` at logon). | **Fig 15** | **T1053.005** |
| `30-persistence-task-verified` | `Get-ScheduledTask MyLoginTask` → State: Ready (verification). | — | Persistence |
| `31-persistence-task-triggered` | `Start-ScheduledTask MyLoginTask` (manual trigger to prove it works). | — | Persistence |

## 🔴 §3.9 Trace hiding
| # / file | What it shows | Report Fig. | MITRE / phase |
|---|---|---|---|
| `32-trace-hiding-timestomp` | `timestomp` sets all MACE timestamps of `reverse.exe` to 2020-01-01. | **Fig 16** | **T1070.006** |

## 🔵 §4 Blue Team — Windows (native live-response)
| # / file | What it shows | Report Fig. | MITRE / phase |
|---|---|---|---|
| `33-win-c2-connections` | `Get-NetTCPConnection` shows the C2 to `192.168.4.155:9001/4443`; start of process triage. | — | §4.1 C2 |
| `34-win-sysmon-process-tree` | **Sysmon Event 1**: `ParentImage=soffice.bin` → `powershell.exe`, with the `.ods` in ParentCommandLine. | **Fig 17** | **T1566.001 / T1204.002** |
| `35-win-powershell-4104` | PowerShell **4104** script-block log containing the malicious `DownloadString` cradle. | — | T1059.001 / T1105 |
| `36-win-scheduled-task-persistence` | `Get-ScheduledTask MyLoginTask` (Ready) + its action (`sh.ps1`). | **Fig 18** | **T1053.005** |
| `37-win-defender-tampering-5007` | `Get-MpComputerStatus` + Defender **Event 5007** (configuration tampering). | **Fig 19** | **T1562.001** |

## 🔵 §5.1 Blue Team — Kibana threat hunting (Discover / KQL)
| # / file | KQL / what it shows | Report Fig. | Result |
|---|---|---|---|
| `38-kibana-hunt-macro-raw` | `process.parent.name:"soffice.bin" and process.name:"powershell.exe"` — raw documents view. | — | 17 |
| `39-kibana-hunt-macro` | Same macro-spawn hunt, with `command_line` / `parent_command_line` columns. | **Fig 21** | 17 · T1566.001 |
| `40-kibana-hunt-downloadstring` | `process.command_line : *DownloadString*` — the download cradle. | — | 84 · T1059.001/T1105 |
| `41-kibana-hunt-c2-detail` | C2 port hunt with a document flyout (destination.ip = 192.168.4.155). | — | 8 |
| `42-kibana-hunt-c2-columns` | Same C2 hunt with destination.port / destination.ip columns added. | — | 8 |
| `43-kibana-hunt-c2` | `destination.port : 9001 or 4443` — final C2 view. | **Fig 22** | 8 · T1071 |
| `44-kibana-hunt-persistence` | `powershell.file.script_block_text : *Register-ScheduledTask*`. | **Fig 23** | 10 · T1053.005 |

## 🔵 §5.2 Blue Team — Kibana detection rules & alerts
| # / file | What it shows | Report Fig. | Notes |
|---|---|---|---|
| `45-kibana-rule-definition` | Rule detail for **T1566.001 – LibreOffice Macro Spawns PowerShell**: About (High/73), Definition (custom query), 5m schedule. | — | rule definition |
| `46-kibana-alert-single-summary` | Alerts page with **1** alert (earlier state, before all rules had fired). | — | superseded |
| `47-kibana-alert-single-detail` | Alert detail view of the single T1566.001 alert. | — | superseded |
| `48-kibana-three-rules-enabled` | Rules management: the **3 custom rules** (T1566.001, T1053.005, T1071) all **Enabled / Succeeded**. | — | proves all 3 rules |
| `49-kibana-three-alerts` | Alerts page: **3 High-severity alerts** on `desktop-marie3n` (T1566.001 ×2, T1071 ×1). | **Fig 24** | ⭐ automatic detection |
| `50-kibana-three-alerts-alt` | Same 3-alert view, alternate framing (no browser chrome). | — | backup of Fig 24 |

## 🔵 §3.10 / §7.6 Remediation — reverting the machine
| # / file | What it shows | Report Fig. | Notes |
|---|---|---|---|
| `51-remediation-detect-and-kill-c2` | `Get-NetTCPConnection` finds the C2 (pid 6636/9912) and `Stop-Process` kills them (attack terminated). | **Fig 20** | remediation |
| `52-remediation-remove-persistence` | `Unregister-ScheduledTask MyLoginTask` + verification it is gone. | — | remove persistence |
| `53-remediation-reenable-defender` | `Set-MpPreference -DisableRealtimeMonitoring $false` → RealTimeProtection True → `Start-MpScan`. | — | restore AV |
| `54-remediation-final-clean` | `Remove-Item reverse.exe` + final `Get-NetTCPConnection` returns nothing (no C2 left). | — | final clean state |

---

### Report figure map (auto-numbered in the docx)
Fig 1 topology · Fig 2 kill chain · Fig 3 `01` · Fig 4 `04` · Fig 5 `06` · Fig 6 `07` · Fig 7 `09`
· Fig 8 `10` · Fig 9 `11` · Fig 10 `13` · Fig 11 `18` · Fig 12 `20` · Fig 13 `24` · Fig 14 `27`
· Fig 15 `29` · Fig 16 `32` · Fig 17 `34` · Fig 18 `36` · Fig 19 `37` · Fig 20 `51` · Fig 21 `39`
· Fig 22 `43` · Fig 23 `44` · Fig 24 `49`.
