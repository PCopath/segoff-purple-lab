# Kanıt (ekran görüntüsü) index — rapor eşlemesi

Raporda her görüntüyü ilgili bölüme koy; altına 1-2 cümle + MITRE etiketi yaz.

## Mevcut görüntüler (images/)

| Dosya (saat) | Ne gösteriyor | Rapor bölümü / MITRE | Durum |
|--------------|---------------|----------------------|-------|
| `...131125.png` | Kali `nc -lvnp 4443` dinleyici açılışı | Descrição do ataque §5.1 · C2 dinleyici | ✅ İyi (ilk satırdaki `command not found` yazım hatasını istersen kırp) |
| `...140342.png` | LibreOffice **Customize → Events**: "Open Document" → `Standard.Module1.OnOpen`, **Save in: Security Checklist.ods** | §5.4 · **weaponization**, olay bağlama | ✅ Çok iyi — dokümanın silahlandırıldığını kanıtlıyor |
| `...140455.png` | Basic IDE — **ESKİ makro** (`Shell()` + base64 `-EncodedCommand`) | §5.4 makro | ⚠️ **YENİDEN ÇEK** — bu çalışmayan eski sürüm. Rapor **çalışan** `WScript.Shell` makrosunu göstermeli (bkz. `artifacts/red/macro/libreoffice-macro.md`) |
| `...151459.png` | LibreOffice **"Security Warning — Enable/Disable Macros"** | §5.4 · **T1204.002** User Execution | ✅ Mükemmel — kullanıcının makroyu etkinleştirme anı |
| `...151615.png` | Kali `nc`: **connect [192.168.4.153] + PS>** | §5.4 · initial access sağlandı (T1566.001) | ✅ Anahtar kanıt — shell düştü |
| `...152210.png` | nc: `whoami` → `desktop-marie3n\test` | §5.4/§5.7 · shell interaktif | ✅ İyi |
| `...152235.png` | nc: `whoami` + `hostname` + `ipconfig` (192.168.4.153) | §5.4/§5.7 · recon | ✅ Çok iyi (152210'un daha tam hâli) |

## 5.6 Meterpreter denemesi + AV tespiti (2. parti)

| Dosya (saat) | Ne gösteriyor | Rapor bölümü / MITRE | Durum |
|--------------|---------------|----------------------|-------|
| `...153210.png` | Kali `msfconsole` multi/handler başladı (9001) | §5.6 · Meterpreter dinleyici | ✅ İyi |
| `...153254.png` | `PS>` shell: `Invoke-WebRequest reverse.exe` + `Start-Process` → shell düştü | §5.6 · payload indirme denemesi (T1105) | ✅ İyi |
| `...153336.png` | Windows Security bildirimi: **"Threats found"** | §5.5 evasão · Blue Team deteção | ✅ İyi |
| `...153430.png` | Protection history: **Threat blocked + quarantined (Severe)** | §5.5 · Blue Team | ✅ Çok iyi |
| `...153455.png` | Detay: **`Trojan:Win64/Meterpreter.AMTB`** karantina, dosya `...\Temp\reverse.exe` | §5.5 · **imza tespiti** | ✅ **Altın kanıt** |
| `sa.png` | Detay: **`Behavior:Win32/Meterpreter.gen!A`** removed, powershell pid 6536 | §5.5 · **davranışsal tespit** | ✅ **Altın kanıt** |

> 📌 **Rapor için kritik**: Bu tespitler hem "neden AV evasion gerekli"yi (Red Team §5.5) hem de
> Defender'ın çift-katman tespitini (Blue Team) kanıtlıyor. Tespit adları: `Trojan:Win64/Meterpreter.AMTB`
> (imza), `Behavior:Win32/Meterpreter.gen!A` (davranış).

## 5.6 Meterpreter + 5.7 Post-exploitation (Defender kapalı — 3. parti)

| Dosya (saat) | Ne gösteriyor | Rapor bölümü / MITRE | Durum |
|--------------|---------------|----------------------|-------|
| `...160454.png` | msfconsole: **Meterpreter session 1 opened** (9001) | §5.6 · Installation+C2 | ✅ Anahtar |
| `...160708.png` | `meterpreter > sysinfo` (DESKTOP-MARIE3N, Win10 19045) | §5.7 · recon | ✅ İyi |
| `...160741.png` | `getuid` → DESKTOP-MARIE3N\test | §5.7 | ✅ İyi |
| `...160858.png` | `getprivs` (SeDebug/SeImpersonate...) | §5.7 | ✅ İyi |
| `...161055.png` | **`getsystem` → NT AUTHORITY\SYSTEM + `hashdump`** (NTLM) | §5.7 · **T1003.002 + priv-esc** | ✅ **Altın kanıt** |

> `test` NTLM: `0cb6948805f797bf2a82807973b89537` (=parola "test"); diğerleri `31d6...c089c0` = boş parola.

| `...182901.png` | `echo '...' > hash.txt` (hash dosyası) | §5.7 · cracking hazırlık | ✅ |
| `...183317.png` | `john --format=NT ... rockyou.txt hash.txt` → **`test (test)`** kırıldı | §5.7 · **T1003.002 → cracking** | ✅ **Altın kanıt** |
| `...183404.png` | `john --show` → `test:test ...` (1 cracked, 0 left) | §5.7 | ✅ İyi |

## 5.8 Persistence (4. parti)

| Dosya (saat) | Ne gösteriyor | Rapor bölümü / MITRE | Durum |
|--------------|---------------|----------------------|-------|
| `...184130.png` | `meterpreter > shell` → powershell → task komutu | §5.8 | ✅ |
| `...184151.png` | `Register-ScheduledTask` → **MyLoginTask, State Ready** | §5.8 · **T1053.005** | ✅ Anahtar |
| `...184233.png` | `Get-ScheduledTask MyLoginTask` → State: Ready (doğrulama) | §5.8 | ✅ İyi |
| `...184351.png` | `Start-ScheduledTask MyLoginTask` (tetikleme) | §5.8 | ✅ |

## §7 BLUE TEAM — Windows tespit (native, live-response)

| Dosya (saat) | Ne gösteriyor | Rapor bölümü / MITRE | Durum |
|--------------|---------------|----------------------|-------|
| `...190730.png` | 7.1 `Get-NetTCPConnection` → C2 `.155:9001` + 7.2 Sysmon-1 başı | §7.1/7.2 · C2 + process | ✅ |
| `...190824.png` | 7.2 Sysmon-1 detay: **ParentImage=soffice.bin**, ParentCommandLine=`...Security Checklist.ods` | §7.2 · **T1566.001/T1204.002** | ✅ **Altın** |
| `...190900.png` | 7.3 PowerShell **4104** (DownloadString içeren zararlı blok) | §7.3 · T1059.001/T1105 | ✅ |
| `...191023.png` | 7.4 `Get-ScheduledTask MyLoginTask` (Ready) + Action (sh.ps1) | §7.4 · **T1053.005** | ✅ |
| `...191117.png` | 7.5 `Get-MpComputerStatus` + Defender **5007** olayları | §7.5 · **T1562.001** | ✅ (RealTime auto-re-enabled; 5007=config tamper kanıtı) |

## §8.A BLUE TEAM — Kibana Discover threat hunting (ECS alanları)

| Dosya (saat) | KQL sorgusu | Sonuç | MITRE |
|--------------|-------------|-------|-------|
| `...204638.png` | `process.parent.name : "soffice.bin" and process.name : "powershell.exe"` | 17 | **T1566.001** ⭐ (command_line + parent_command_line kolonlu) |
| `...204848.png` | `process.command_line : *DownloadString*` | 84 | T1059.001 / T1105 |
| `...205510.png` | `destination.port : 9001 or destination.port : 4443` | 8 | T1071 (dest.ip=192.168.4.155 kolonlu) |
| `...210000.png` | `powershell.file.script_block_text : *Register-ScheduledTask*` | 10 | **T1053.005** |

> Not: veri `logs-*` data view, `.ds-logs-windows.sysmon_operational-*` / `powershell_operational-*`.
> ⚠️ Bu §8 ancak ES OOM + agent re-enroll düzeltilince çalıştı (bkz. TROUBLESHOOTING #L9/#L10).

## §8.B BLUE TEAM — Security Rule + tetiklenen Alert 🎯

| Dosya (saat) | Ne gösteriyor | Bölüm |
|--------------|---------------|-------|
| `...2117....png` | Rule detay: About (High/73) + Definition (custom query, logs-*) + Schedule | §8.B kural tanımı |
| `...2126/alert.png` | **Alerts: 1 High alert** — "T1566.001 - LibreOffice Macro Spawns PowerShell", host desktop-marie3n, reason: powershell.exe ← soffice.bin | §8.B · **otomatik tespit** ⭐⭐ |

> Kural: `process.parent.name:"soffice.bin" and process.name:"powershell.exe"`, Custom query, High/73,
> MITRE T1566.001, 5m schedule. `.ods` tekrar açılınca kural taze olayı yakalayıp **Alert üretti.**
> (Opsiyonel ek kanıt: Rules → **MITRE ATT&CK Coverage** ekranı — Initial Access altında kural "Enabled".)

## Hâlâ eksik (ilerledikçe çekilecek)
- [ ] §5.2 Payload: `msfvenom` komutu + `sh.ps1` + `python3 -m http.server 8000`
- [ ] §5.3 GoPhish kampanyası (Delivery kanıtı: Sent/Opened/Clicked)
- [ ] §5.4 **Çalışan `WScript.Shell` makrosu** (140455'in yerine)
- [ ] §5.6 Meterpreter oturumu (`meterpreter >`)
- [ ] §5.7 `hashdump` + John the Ripper
- [ ] §5.8 Persistence (Scheduled Task)
- [ ] §5.9 Rastro gizleme (timestomp/clearev)
- [ ] Setup: `ip a`/`ipconfig`, Kibana login, Discover'da log
- [ ] Blue Team Windows: netstat 4443, process ağacı (soffice→powershell), Event 4104
- [ ] Blue Team Kibana: KQL sorguları, Security Rule + tetiklenen Alert, MITRE coverage

> İpucu: bu `images/` klasörünü kullanmaya devam et; raporu yazarken bu index sırasına göre yerleştir.
> İstersen dosyaları `5-1-listener.png` gibi yeniden adlandırırız (opsiyonel).
