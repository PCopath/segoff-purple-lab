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
