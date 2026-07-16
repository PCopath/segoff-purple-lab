# Lab Günlüğü (Lab Journal)

Bu dosya projede **ne yaptığımızın** kronolojik kaydı. Her oturumda: tarih, faz, atılan adımlar,
sonuç, alınan ekran görüntüleri. Hatalar ve çözümleri `TROUBLESHOOTING.md`'de; buradan oraya
referans veriyoruz. Rapor yazarken bu günlük ham malzemen olacak.

Kayıt formatı:
```
## <tarih> — Oturum N: <başlık>
**Faz:** ... **Süre:** ...
### Yapılanlar
- ...
### Sonuç / durum
- ...
### Kanıt
- evidence/.../dosya.png
### Notlar / hatalar
- Bkz. TROUBLESHOOTING.md #<id> (varsa)
```

---

## 2026-07-16 — Oturum 0: Proje kurulumu (repo + plan)
**Faz:** 0 (hazırlık) · **Süre:** ~kısa

### Yapılanlar
- `REHBER_Sinav_Projesi.pdf` (24 sayfa) baştan sona okundu; proje kapsamı çıkarıldı.
- Ortam tespiti:
  - git 2.52.0 mevcut.
  - `vmrun.exe` mevcut: `C:\Program Files (x86)\VMware\VMware Workstation\vmrun.exe`
    → VM açma/kapama ve (VMware Tools varsa) guest komut çalıştırma potansiyeli var.
  - 3 proje VM'i bulundu (VMware inventory):
    - `D:\Virtual Machines\Purple MCiber.vmx` → Saldırgan Kali (.155 olacak)
    - `D:\Virtual Machines\Windows 10 x64 MCiber.vmx` → Kurban (.153)
    - `D:\Virtual Machines\Elastic purple.vmx` → SIEM/Kibana (.152)
  - Şu an çalışan VM yok (`vmrun list` → 0). VM'ler henüz hiç açılmamış.
- Repo iskeleti oluşturuldu: `C:\Users\balci\Desktop\Dev\segoff-purple-lab`
  - `docs/` (00–09 playbook'lar), `artifacts/red|blue`, `evidence/`, `report/`, `checklists/`.
- Tüm playbook'lar rehberden yapılandırıldı; artifact'lar (macro, msf komutları, KQL, rule'lar) hazırlandı.
- git deposu başlatıldı, ilk commit atıldı.

### Sonuç / durum
- Faz 0 tamam. Sıradaki: **Faz 1 — Lab kurulumu** (`docs/01-lab-setup.md`).

### Kanıt
- (bu oturumda ekran görüntüsü yok — kurulum aşaması)

### Notlar
- Rehberdeki teslim/sunum tarihleri (09–10/07/2026) bugünün (16/07/2026) gerisinde görünüyor;
  gerçek teslim tarihi kullanıcı ile doğrulanacak.

---

## 2026-07-16 — Oturum 1: Lab kurulumu (Faz 1) başladı
**Faz:** 1 · **Araç:** vmrun (host'tan orkestrasyon)

### Yapılanlar
- **Ağ topolojisi çözüldü (önemli):** VMware `netmap.conf` + `vmnetdhcp.conf` okundu.
  - **VMnet8 (NAT) = `192.168.4.0/24`** (host gw `192.168.4.1`, DHCP `.128–.254`). Proje subnet'i BU.
  - VMnet1 (Host-only) = `192.168.17.0/24` (farklı, kullanılmıyor).
  - 3 VM'in de `.vmx`'inde `ethernet0.connectionType = "nat"` → hepsi VMnet8'de.
  - **Karar:** Rehberdeki "VMnet1'i Host-only 192.168.4.0 yap" adımı ATLANDI — lab zaten NAT/VMnet8'de
    doğru subnet'te + internetli (GoPhish kurulumu için gerekli). İzolasyon Faz 2'ye ertelendi.
- **VM'ler açıldı** (vmrun start, GUI):
  - Elastic purple (SIEM) → IP **192.168.4.152** doğrulandı ✅ (rehberle birebir)
  - Windows 10 x64 MCiber (kurban) → IP **192.168.4.153** doğrulandı ✅
  - Purple MCiber (saldırgan Kali) → başlatıldı; IP tespiti sürüyor (→ .155 yapılacak)
  - Her iki hazır VM'de VMware Tools çalışıyor (IP anında raporlandı) → vmrun ile guest komutu mümkün.
- **Kurban snapshot'ı alındı:** `temiz-baslangic` (vmrun snapshot) ✅ — Faz 5 geri dönüş noktası hazır.
- Repo güncellendi: `docs/01-lab-setup.md` A bölümü gerçek topolojiye göre düzeltildi; README durum panosu.

### Sonuç / durum
- Elastic .152 + Windows .153 ayakta ve doğrulanmış; kurban snapshot'lı. Kali açıldı, IP bekleniyor.
- Sırada: (a) Kibana Discover'da Windows logu akıyor mu doğrula, (b) Kali IP → .155, (c) GoPhish kur.

### Kanıt (alınacak)
- `evidence/setup/`: Kibana login, Discover logs-*, (sonra) Kali .155, msfconsole, GoPhish panel.

### Notlar / hatalar
- Rehberdeki "Kali .152 çakışması" uyarısı geçerli olabilir; Kali IP gelince kontrol edilecek.
- Henüz hata yaşanmadı.

---

## 2026-07-16 — Oturum 1 (devam): Kali .155 + GoPhish + kurban durumu
**Faz:** 1 · **Araç:** vmrun guest automation (host'tan headless orkestrasyon)

### Yapılanlar & sonuçlar
- **Kali IP → statik 192.168.4.155** (nmcli "Wired connection 1"). Guest içi doğrulandı; internet+DNS+.152 OK.
  - Not: Kali DHCP'de **.154** ile açıldı (rehberin "çakışma .152" uyarısı bizde olmadı); .155'e sabitlendi.
  - Kali hostname: `kali-purple-caldera-mciber` (isimde "caldera" geçse de bu bizim saldırgan VM'imiz;
    msfconsole+msfvenom var, doğru makine).
- **GoPhish kuruldu** — ama önce keyring hatası (bkz. TROUBLESHOOTING **#K2/#L1**). Keyring yenileyince
  `gophish 0.12.1-0kali5` kuruldu. Config `listen_url` → `0.0.0.0:3333` yapıldı, servis `active`.
  - **Panel:** `https://192.168.4.155:3333` (HTTPS, self-signed) · giriş **admin / kali-gophish**
    (Kali paket varsayılanı — **ilk girişte değiştir**). Portlar: 3333 (admin), 80 (phish).
- **Kurban (.153) durumu** (vmrun, `test` = local admin/High integrity):
  - Elastic Agent: **Running** ✅ · Sysmon64: **Running** ✅ (winlog event_id:1 zenginliği var)
  - Defender: **RealTimeProtection=ON, TamperProtection=ON** → 5.5 disable adımı engellenir (bkz. **#L3**)
  - **Office/Excel YOK** ⛔ (sadece OneNote) → klasik `.xlsm` makro vektörü çalışmaz (bkz. **#L2**) → KARAR gerekiyor.
- vmrun guest exec kalıbı oturdu (script-kopyala-çalıştır); tuzaklar **#L4**'te.

### Durum / sırada
- ✅ Faz 1 çoğu tamam: ağ, 3 VM (.152/.153/.155), snapshot, GoPhish, Metasploit, agent+sysmon.
- ⛔ **Bloker:** kurbanda Office yok → initial-access vektörü kararı (A: Office kur / B: .hta-.lnk pivot / C: LibreOffice).
- ⬜ Kullanıcının yapacağı doğrulamalar: Kibana Discover'da .153 logları; GoPhish paneline giriş + şifre değiştir.

### Kanıt (alınacak)
- `evidence/setup/`: Kali .155 (`ip a`), GoPhish panel + login, Kibana Discover logs-*, msfconsole.

## 2026-07-16 — Oturum 1 (devam 2): Office blokeri çözüldü → LibreOffice
**Faz:** 1 · **Karar:** initial-access vektörü = **LibreOffice Calc (.ods) makro** (kullanıcı seçti)

### Yapılanlar & sonuçlar
- Vektör kararı: Office kurulamadığı için **LibreOffice** (kullanıcı tercihi). Aynı MITRE
  (T1566.001/T1204.002/T1059.001); PowerShell parent = `soffice.bin`.
- **LibreOffice kurulumu (kurban .153):**
  - Önce `winget install TheDocumentFoundation.LibreOffice` denendi → **başarısız** (headless winget,
    exit 0x8A15000F). Bkz. **#L5**.
  - Fallback: resmi MSI doğrudan indirildi + sessiz kuruldu → **LibreOffice 26.2.4** (`soffice.exe`,
    `scalc.exe` var). URL: documentfoundation.org stable/26.2.4. `msiexec /qn`.
  - Kurulum sırasında vmrun bir an "VMware Tools not running" verdi (Tools install esnasında yeniden
    başladı) ama kurulum guest içinde tamamlandı; Tools geri geldi. Bkz. **#L6**.
- Guest'teki geçici scriptler temizlendi; **yeni snapshot `temiz-lab-hazir`** alındı (LibreOffice
  dahil, saldırı öncesi temiz hâl → Faz 5 revert hedefi).
- **Repo artifact/doc'ları LibreOffice'e uyarlandı:**
  - Yeni: `artifacts/red/macro/libreoffice-macro.md` (LibreOffice Basic makro + base64 EncodedCommand
    payload + .ods oluşturma adımları). `ThisWorkbook.vba` "Office alternatifi" olarak işaretlendi.
  - Kibana ana kuralı & hunting: `EXCEL.EXE→explorer.exe` → **`soffice.bin→powershell.exe`**;
    ayrıca `-EncodedCommand` tespiti eklendi. `docs/03,04,08,09` + blue artifact'ları güncellendi.

### Durum
- ✅ **Faz 1 TAMAM.** Lab tamamen hazır (3 VM, GoPhish, MSF, LibreOffice, snapshot'lar).
- Sıradaki (kullanıcı, interaktif): (1) `.ods` zararlı dosyayı LibreOffice GUI'de oluştur
  (`libreoffice-macro.md`), (2) Kibana Discover'da .153 loglarını doğrula, (3) GoPhish panel giriş+şifre.
- Sonra **Faz 2** (saldırı) — Claude Kali tarafını (listener, msfvenom, GoPhish kampanya) sürebilir.

## 2026-07-16 — Oturum 1 (devam 3): VM suspend/resume ekran sorunu + güncelleme
**Faz:** 1 (operasyonel kesinti) · **Sonuç:** çözüldü

- Kullanıcı host'u suspend edip açtı → Windows konsolu siyah/"vmware" logosu kaldı (OS ayaktaydı,
  Tools yanıt veriyordu; sadece display render etmiyordu). Detay + çözüm: **TROUBLESHOOTING #L7**.
- Denenen ama işe yaramayan: tıkla+tuş, powercfg no-sleep, suspend+resume.
- **Çözüm:** guest'e soğuk restart (`shutdown /r`). Boot sırasında Windows bekleyen güncellemeleri
  kurdu (~%93, birkaç dk). Sonrası: masaüstü render OK, `test` girişli.
- **Doğrulama (post-update):** build 19045.6456; LibreOffice ✅, Elastic Agent + Sysmon64 Running ✅,
  Defender ON/Tamper ON; bekleyen reboot yok. Lab yine hazır.
- **Yapılacak:** kurbanda Windows Update duraklat + Faz 2 izolasyon (kullanıcı onayıyla).

## 2026-07-16 — Oturum 2: Faz 2 başladı (saldırı altyapısı)
**Faz:** 2 · **Araç:** vmrun (Kali headless) + kullanıcı (interaktif)

### Yapılanlar
- **Windows Update durduruldu** (kurban): policy `NoAutoUpdate=1`; `wuauserv`/`UsoSvc`/`bits` → Disabled+Stopped.
  `WaaSMedicSvc` korumalı (disable edilemedi) ama durduruldu → internet izolasyonuyla birlikte yeterli.
- **Kali saldırı altyapısı:**
  - `msfvenom` ile `reverse.exe` üretildi (windows/x64/meterpreter/reverse_tcp, 192.168.4.155:9001), 7168 B.
  - **Port çakışması yakalandı:** payload'ı :80'de servis edecektim ama **GoPhish phish sunucusu :80'i**
    kullanıyor. Payload'ı **:8000**'e taşıdım (`python3 -m http.server 8000 ~/Desktop/meta`). Test: 200, 7168 B.
  - `nc`, `msfconsole` hazır. GoPhish :3333 (admin) + :80 (phish) çalışıyor.
  - Repo: 5.6 ve payload artifact'ı :8000'e güncellendi.

### Durum / sırada (interaktif — kullanıcı + Claude birlikte)
- Kullanıcı: (1) `.ods` zararlı dosyayı LibreOffice'te oluştur, (2) Kali'de 2 terminalde listener aç
  (`nc -lvnp 4443`, `msfconsole -q -r msf-listener.rc`), (3) `.ods`'yi kurbanda aç → "Enable Macros".
- ⚠️ **Canlı test noktası:** Defender+Tamper AÇIK. Stage-1 PS shell AMSI'ye takılır mı, stage-2 reverse.exe
  Defender'a yakalanır mı → göreceğiz; gerekirse in-memory Meterpreter / Shellter / obfuscation'a döneriz
  (her iki sonuç da Blue Team için iyi hikaye).

## 2026-07-16 — Oturum 2 (devam): Saldırı öncesi snapshot (3 VM)
**Faz:** 2 · **Not:** kullanıcının isabetli refleksi

- Initial access'i (makro `.ods`) tetiklemeden **hemen önce**, 3 VM'in de canlı (bellek dahil)
  snapshot'ı alındı: ad **`saldiri-oncesi`**.
  - Windows: temiz-baslangic / temiz-lab-hazir / **saldiri-oncesi**
  - Kali: **saldiri-oncesi** (ilk snapshot) · Elastic: **saldiri-oncesi** (ilk snapshot)
- Bu an: LibreOffice `.ods` (Security Checklist.ods) makrosu gömülü + "Open Document" olayına bağlı
  (Save in = doküman, doğrulandı ekranda), GoPhish + HTTP:8000 + reverse.exe hazır, `nc 4443` bekliyor.
- **Faz 5 geri dönüş:** 3 VM'i `saldiri-oncesi`'ne revert → temiz "silahlı ama ateşlenmemiş" hâl.
  (Rapordaki "reverter a máquina ao seu estado inicial" için birincil yol.)

## 2026-07-16 — Oturum 2 (devam): INITIAL ACCESS ÇALIŞIYOR ✅ (5.4)
**Faz:** 2 · **Sonuç:** LibreOffice makro → reverse shell tam zinciri kuruldu

### Ne oldu
- `.ods` makro tetiklenmesinde uzun bir hata ayıklama yapıldı (detay: TROUBLESHOOTING **#L8** — raporda
  "sorun-çözüm" için birebir kullanılacak). Özet zincir: payload OK → ağ/nc OK → Defender/AMSI blok YOK →
  olay bağlama (dom:load, location=document) OK → makro tetikleniyor (MsgBox) → **suçlu: LibreOffice
  `Shell()` process başlatamıyor.**
- **Çözüm:** makroda `Shell()` yerine **`WScript.Shell.Run`** + payload'ı **download cradle** (T1105) ile
  Kali `:8000/sh.ps1`'ten çek. `.ods` açılınca (Enable Macros) makro çalıştı →
  `connect ... [192.168.4.153] ... PS>` → **reverse shell bağlandı.** 🎯
- Repo güncellendi: `artifacts/red/macro/libreoffice-macro.md` (çalışan sürüm — WScript.Shell + cradle +
  sh.ps1 + .ods adımları), TROUBLESHOOTING #L8.

### Rehber karşılığı
- 5.1 Listener (nc 4443) ✅ · 5.2 Payload (sh.ps1 @ :8000) ✅ · **5.4 Initial Access ✅**
  (T1566.001 + T1204.002 + T1059.001 + T1105).

### Sırada
- Shell'i kullan (whoami/hostname) → sonra **5.6 Meterpreter'a yükseltme** + **5.7 hashdump** (Metasploit).
- Kanıt: `evidence/red/` — nc bağlantı ekranı, whoami çıktısı alınacak.

## 2026-07-16 — Oturum 2 (devam): 5.6 Meterpreter denemesi → Defender yakaladı (evasão do AV)
**Faz:** 2 · **Sonuç:** ham reverse.exe yakalandı = ödevin "evasão do antivírus" anı

### Ne oldu
- Kali'de `msfconsole` multi/handler (9001) başlatıldı. `PS>` shell'inden `reverse.exe` (:8000) indirilip
  `Start-Process` ile çalıştırıldı.
- **Defender iki katmanda yakaladı** (kanıt: images `153336/153430/153455/sa.png`):
  - İmza: **`Trojan:Win64/Meterpreter.AMTB`** → `C:\Users\test\AppData\Local\Temp\reverse.exe` **karantina**.
  - Davranış: **`Behavior:Win32/Meterpreter.gen!A`** → powershell (pid 6536) **removed**.
- Yan etki: Defender o powershell'i öldürünce **initial-access nc shell'i de düştü**. Meterpreter açılmadı.

### Anlamı (rapor)
- **Red Team §5.5 (evasão do antivírus):** ham msfvenom payload'ı imza+davranışla yakalanır → atlatma gerekir.
- **Blue Team (deteção):** Defender çift-katman tespiti; tehdit adları + karantina/removed kanıtı.
- ⚠️ Not: **Tamper Protection AÇIK** → `Set-MpPreference` ile Defender kapatılamaz (#L3).

### Sırada (KARAR gerekiyor)
Meterpreter'ı çalıştırmak için yol seçimi:
- (A) **Shellter** ile Meterpreter'ı meşru bir PE'ye (putty.exe) enjekte → imza atlatma denemesi (rehber yöntemi).
- (B) **Defender'ı elle kapat** (Windows Security GUI: Tamper Protection + Real-time OFF) → reverse.exe çalışsın
  → Meterpreter → 5.7 hashdump/5.8 persistence tamamlansın. Rapora "gerçek senaryoda evasion" olarak yaz.
- (C) İkisi birden: evasion'ı göster (A) + post-exploitation'ı tamamla (B). **En dolu rapor bu.**

## 2026-07-16 — Oturum 2 (devam): 5.6 Meterpreter + 5.7 hashdump ✅ (Defender kapalı)
**Faz:** 2 · **Sonuç:** tam Meterpreter zinciri + SYSTEM + SAM dump

### Ne yapıldı
- Kullanıcı Defender'ı elle kapattı (Tamper + Real-time OFF; reverse.exe karantinadan restore edildi).
  Claude doğruladı: `RealTimeProtectionEnabled=False, IsTamperProtected=False`.
- reverse.exe çalıştırıldı → 9001'e **Established** → **Meterpreter session 1 opened** (images `160454`).
- 5.7: `sysinfo` / `getuid` (test) / `getprivs` (SeDebug, SeImpersonate...) → **`getsystem`** (Named Pipe
  Impersonation) → `getuid` = **NT AUTHORITY\SYSTEM** → **`hashdump`** (images `161055`).
  - NTLM: `test:...:0cb6948805f797bf2a82807973b89537` (parola muhtemelen "test"); Administrator/Guest/
    DefaultAccount = `31d6...c089c0` (boş parola).
- MITRE: T1055/priv-esc, **T1003.002** (SAM dump). AV: **T1562.001** (Defender elle kapatıldı, Tamper scripted'i engelledi).

### Sırada
- 5.7 devam: John the Ripper ile `test` hash'ini kır (`--format=NT`, rockyou).
- Sonra 5.8 Persistence (Scheduled Task), 5.9 rastro gizleme (timestomp/clearev).
- ⚠️ Bitince Defender'ı geri aç (5.9/temizlik) VEYA snapshot `saldiri-oncesi`'ne dön.

## 2026-07-16 — Oturum 2 (devam): 5.7 John + 5.8 Persistence ✅
**Faz:** 2

- **5.7 devam:** rockyou yoktu → `apt install wordlists` + gunzip → `john --format=NT` ile **`test:test`**
  kırıldı (images 182901/183317/183404). hashdump → offline cracking zinciri tamam.
- **5.8 Persistence:** Meterpreter `shell` → powershell → `Register-ScheduledTask MyLoginTask`
  (AtLogOn, RunLevel Highest, sh.ps1 indir-çalıştır) → **State Ready** (images 184130-184351). **T1053.005.**
- **Sırada 5.9 (rastro gizleme):** `timestomp` + `clearev`.
  ⚠️ **ÖNEMLİ SIRA:** `clearev` yerel Windows loglarını siler → Windows Event Viewer tespit kanıtını
  (§7: 4688, 4104, Defender) **clearev'den ÖNCE** almalıyız. Kibana zaten merkezi kopyayı tutuyor
  (Elastic Agent gerçek zamanlı) → clearev'in "merkezi loglama kazanır" hikayesi Blue Team'de anlatılacak.

## 2026-07-16 — Oturum 3: §7 Blue Team Windows tespit ✅ (clearev'den önce)
**Faz:** 3 (Blue/Windows) · **Karar:** clearev'i erteleyip önce loglar dururken tespit yapıldı

- Claude vmrun ile tüm tespitleri önden doğruladı; sonra kullanıcı kurbanda **Admin PowerShell**'de çalıştırıp
  ekran aldı (images `190730`–`191117`). **Hepsi hatasız.**
  - 7.1 C2: `.153:51435 → .155:9001` Established (reverse pid 9912).
  - 7.2 **Sysmon Event 1: soffice.bin → powershell.exe** (ParentCommandLine = `...Security Checklist.ods`) ⭐
  - 7.3 PowerShell 4104 (DownloadString'li zararlı blok).
  - 7.4 `MyLoginTask` Ready + action (T1053.005).
  - 7.5 Defender: RealTime **auto-re-enabled** (True görünüyor) ama **Event 5007** config-tamper izleri var (T1562.001).
- Metodoloji notu (kullanıcı sordu): §7 = endpoint live-response/triyaj (gerçek IR tekniği); §8 = merkezi SIEM.
  İkisi de ödevde zorunlu. Rapora "katmanlı tespit" olarak çerçevele.

### Sırada
- **§8 — Kibana (Elastic):** Discover KQL threat hunting + en az 1 Security Rule (asıl puan). Veri zaten Elastic'te.
- Sonra 7.6 saldırıyı durdurma + 5.9 clearev (finalde) + Faz 5 cleanup/revert.

## 2026-07-16 — Oturum 3: §8 Kibana altyapı krizi + threat hunting ✅
**Faz:** 4 (Blue/Kibana) · **Büyük mücadele, çözüldü**

### Altyapı sorunları (rapor için altın "SIEM operasyonu" hikayesi)
1. **ES OOM** (#L9): Elastic VM 4GB'a ES+Kibana+Fleet sığmadı, ES OOM-kill. RAM 6GB'a çıkarıldı (VM
   power off → memsize 4096→6144 → aç). ES yellow.
2. **Agent orphan** (#L10): kurbanın agent'ı Fleet'e kayıtlı değildi (ES/Fleet uzun ölü kalınca). ES'te
   kurban verisi 0. **Re-enroll** ile (`elastic-agent enroll --force`) düzeldi → kurban online, backlog aktı.
3. Kibana `192.168.4.152:5601`'de bind (localhost değil) — API çağrıları buna göre.

### §8.A Discover threat hunting (ECS alanları, logs-*) — ✅ 4 sorgu, hepsi doğrulandı
- `process.parent.name:"soffice.bin" and process.name:"powershell.exe"` → **17** (T1566.001 ⭐)
- `process.command_line:*DownloadString*` → **84** (T1059.001/T1105)
- `destination.port:9001 or 4443` → **8** (T1071, dest.ip=192.168.4.155)
- `powershell.file.script_block_text:*Register-ScheduledTask*` → **10** (T1053.005)
- Kanıtlar: images `204638/204848/205510/210000`. Repo `kibana-hunting-kql.md` doğrulanmış sorgularla güncellendi.

### Sırada
- **§8.B Security Rule** (zorunlu): `soffice.bin→powershell.exe` Custom query rule + MITRE T1566.001 +
  canlı Alert tetikleme (.ods tekrar aç).
- Sonra 7.6 saldırıyı durdurma, 5.9 clearev, Faz 5 cleanup/revert, rapor yazımı.

<!-- Yeni oturumları buraya ekle. -->
