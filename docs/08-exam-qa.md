# 08 — Sınavda çıkabilecek sorular + cevapları

Hoca sunumdan sonra tartışacak. Bunlara hakim ol; kendi cümlelerinle anlatabilmelisin.

### S: Bind shell ile reverse shell farkı nedir? Neden reverse kullandın?
Bind shell'de **kurban bir portta dinler, saldırgan bağlanır** — ama firewall genelde dışarıdan
gelen bağlantıları engeller. Reverse shell'de **kurban saldırgana bağlanır**; firewall içeriden
dışarıya çıkışa genelde izin verir. Bu yüzden reverse shell firewall'u atlatır.

### S: Meterpreter neden migrate yapıyor?
İlk oturum kısa ömürlü bir süreçte (ör. `reverse.exe`) çalışır; kurban onu kapatırsa oturum düşer.
`explorer.exe` / `notepad.exe` gibi kalıcı bir sürece taşınınca oturum **daha dayanıklı ve gizli**
olur (T1055 Process Injection mantığı).

### S: `winlog.event_id:1 and process.name:powershell.exe and process.parent.name:soffice.bin` kuralı neden işe yarıyor?
Normal kullanımda **LibreOffice (soffice.bin) asla powershell.exe doğurmaz**. Bu parent-child
ilişkisi neredeyse yalnızca bir makronun kod çalıştırmasıyla oluşur → **yüksek isabet, düşük
yanlış-pozitif**. T1566.001'in tipik davranışsal imzası. (MS Office olsaydı aynı mantık:
`EXCEL.EXE → explorer.exe/powershell.exe`.)

### S: Kurbanda Office yoktu, LibreOffice kullandın — saldırı hâlâ geçerli mi?
Evet. T1566.001 "Spearphishing **Attachment**" herhangi bir zararlı ek demek; Office makrosu sadece
en yaygın örneği. LibreOffice Calc makrosu da aynı üç tekniği tetikler: **T1566.001** (ek),
**T1204.002** (kullanıcı "Enable Macros"a basar), **T1059.001** (PowerShell). Davranışsal tespit de
aynı kalır, sadece parent süreç `soffice.bin`. Ayrıca payload `-EncodedCommand` (base64) kullandı →
**T1027** obfuscation, ama bu da `-enc` imzasıyla kolayca yakalanır.

### S: Saldırgan Defender'ı kapattı; bunu nasıl fark ederiz?
Windows Defender Operational log'unda **Event ID 5001/5007**, veya `Get-MpComputerStatus`'ta
`RealTimeProtectionEnabled=False`. Kibana'da `process.command_line:*DisableRealtimeMonitoring*`.
Ayrıca **Tamper Protection** açık olsaydı bu komut engellenirdi.

### S: `clearev` ile loglar silindi; artık tespit imkânsız mı?
Hayır. (1) `clearev`'in kendisi log üretir (**Event 1102** – log temizlendi). (2) Elastic Agent
olayları **gerçek zamanlı** olarak SIEM'e aktardığı için kurbandaki loglar silinse bile **merkezi
kopya kalır**. Bu, merkezi loglamanın neden kritik olduğunun kanıtı.

### S: Kill Chain'i nerede kırabilirdik?
En ucuz yer **Delivery/Exploitation**: makroları kapatmak + kullanıcı eğitimi phishing'i baştan
durdurur. Sonra **Installation**: ASR kuralı "Office child process engelle". Sonra **C2**: egress
filtreleme. Katmanlı savunma = birden çok kırılma noktası.

### S: msfvenom payload'ı neden Defender'a yakalandı, Shellter'lı neden yakalanmadı?
Ham msfvenom çıktısının **bilinen bir imzası** var. Shellter payload'ı meşru bir PE'ye (putty.exe)
enjekte edip akışı değiştirdiği için **imza eşleşmesi bozulur** (T1027 Obfuscation / T1036
Masquerading). Yine de davranışsal EDR (Elastic Defend) çalışma anında yakalayabilir.

---
### Ek olası sorular (hazırlıklı ol)
- **Neden Purple Team?** Saldırı ve savunmayı birlikte görmek → tespit kurallarını gerçek saldırı
  davranışına göre kalibre etmek. Kırmızı bulur, mavi kapatır.
- **Sysmon olmadan bu tespitler olur muydu?** Kısmen — 4688 process creation açıksa olur ama
  Sysmon `command_line`, parent süreç, hash gibi zengin alanlar verir → kural kalitesi artar.
- **Risk score / severity neye göre?** İş etkisi + isabet. Makro→explorer çok nadir ve yüksek
  güven → High/73 mantıklı.
