# 00 — Master Plan ve İlerleme Takibi

Proje 7 fazda ilerliyor. Her faz bir "oturum". Bir faz bitmeden diğerine geçme (bağımlılıklar var).
Her fazın sonunda: (a) ekran görüntüleri alındı mı, (b) günlüğe işlendi mi, (c) rapor bölümü
dolduruldu mu — kontrol et.

---

## Faz akışı

```
Faz 1: Lab kurulumu ──► Faz 2: Saldırı ──► Faz 3+4: Tespit ──► Faz 5: Temizlik
                                                                      │
                                            Faz 6: Rapor ◄────────────┘
                                                  │
                                            Faz 7: Sunum provası
```

---

## Faz 1 — Lab kurulumu  🔄 (çoğu tamam; 1 bloker)
**Playbook:** `docs/01-lab-setup.md` · **Rapor bölümü:** Setup do Laboratório
- [x] Ağ: NAT/VMnet8 = 192.168.4.0/24 (rehberdeki Host-only adımı gereksiz — zaten doğru subnet+internet)
- [x] 3 VM açıldı (Elastic .152, Windows .153, Kali .155)
- [x] Saldırgan Kali IP'si .155'e çekildi (DHCP .154 → statik .155; beklenen .152 çakışması olmadı)
- [x] Kali → .152 (Elastic) + internet ping OK. (Kali → .153 Windows ICMP Firewall'a takılıyor; #K3, saldırı için gerekli değil)
- [x] Windows kurbanda **`temiz-baslangic` snapshot** alındı (vmrun)
- [x] Elastic Agent **Running** + Sysmon64 **Running** (kurban); Kibana Discover doğrulaması → kullanıcı yapacak
- [x] GoPhish kuruldu (keyring fix sonrası) ve panel açılıyor: `https://192.168.4.155:3333` (admin/kali-gophish)
- [x] Metasploit mevcut (`/usr/bin/msfconsole`, `msfvenom`)
- [x] ✅ Office blokeri çözüldü → **LibreOffice 26.2.4 kuruldu** (vektör = .ods makro, parent `soffice.bin`)
- [x] `temiz-lab-hazir` snapshot (LibreOffice dahil, saldırı öncesi) alındı
- [ ] ⚠️ Defender Tamper Protection AÇIK → 5.5 disable adımı engellenir (Faz 2'de ele alınacak, bkz. `#L3`)
- [ ] ⬜ Kullanıcı doğrulaması: Kibana Discover'da .153 logları; GoPhish paneline giriş + şifre değiştir
- **Kanıt:** `evidence/setup/` (ip a, ping, Kibana Discover, GoPhish panel, msfconsole, LibreOffice)

**Faz 1 sonucu:** ✅ Lab hazır. Sıradaki = Faz 2 (saldırı), ama önce kullanıcı .ods'yi LibreOffice'te
oluşturacak (`artifacts/red/macro/libreoffice-macro.md`) + Kibana/GoPhish doğrulamaları.

## Faz 2 — Red Team (saldırı)  🔄
**Playbook:** `docs/02-red-team.md` · **Rapor bölümü:** Descrição do ataque
- [x] 5.1 Listener kuruldu (`nc -lvnp 4443` — düz TCP reverse shell; Meterpreter değil)
- [x] 5.2 Payload hazır (sh.ps1 reverse shell + reverse.exe; HTTP servis `:8000`)
- [x] **5.3 GoPhish kampanyası ✅** — kendi Gmail SMTP relay'i (App Password, :587) ile gerçek kampanya. Attempt 1: `.ods` eki (T1566.001) → Gmail bloklu (`552 5.7.0`, #L11 bulgusu). Attempt 2: link (T1566.002) → **Sent/Opened/Clicked = 1/1/1**. Eğitici landing page (kimlik toplamıyor). Kanıt: `images/` 2026-07-17 015231/015709/015801/015827
- [x] **5.4 Initial Access ✅** — .ods makro (WScript.Shell + cradle) → reverse shell (T1566.001+T1204.002+T1059.001+T1105)
- [x] **5.5 AV Evasion ✅** — Defender ham reverse.exe'yi yakaladı (Trojan:Win64/Meterpreter.AMTB + Behavior:...gen!A); Tamper scripted kapatmayı engelledi (T1562.001) → elle kapatıldı
- [x] **5.6 Meterpreter ✅** — session 1 opened (:9001), sysinfo/getuid OK
- [x] **5.7 Post-exploitation ✅** — getsystem (NT AUTHORITY\SYSTEM) + hashdump (T1003.002); John ile kırma sırada
- [x] **5.8 Persistence ✅** — Scheduled Task `MyLoginTask` (AtLogOn → sh.ps1), State Ready (T1053.005)
- [ ] 5.9 Rastro gizleme — timestomp / clearev (⚠️ clearev'den ÖNCE Windows Event Viewer kanıtı al!)
- **Kanıt:** `evidence/red/` (her adımın ekranı)

## Faz 3 — Blue Team / Windows tespit  🔄 (7.1–7.5 ✅)
**Playbook:** `docs/03-blue-team-windows.md` · **Rapor bölümü:** Deteção no Windows
- [x] 7.1 C2 bağlantısı (Get-NetTCPConnection → `.155:9001`, reverse pid 9912)
- [x] 7.2 Process ağacı — **Sysmon Event 1: soffice.bin → powershell.exe** (+ParentCommandLine .ods)
- [x] 7.3 PowerShell 4104 (DownloadString zararlı blok)
- [x] 7.4 Persistence (MyLoginTask Ready)
- [x] 7.5 Defender tampering (Event 5007; RealTime auto-re-enabled)
- [ ] 7.6 Saldırıyı sonlandırma (kill + kaldır + Defender aç) — Blue Team sonunda
- **Kanıt:** `evidence/blue-windows/`

## Faz 4 — Blue Team / Kibana tespit + Security Rule  ✅  ← **puanın büyük kısmı — TAMAM**
**Playbook:** `docs/04-blue-team-kibana.md` · **Rapor bölümü:** Deteção no Kibana
- [x] 8.A Discover threat hunting — **4 KQL** doğrulandı (soffice→ps 17, DownloadString 84, C2 8, ScheduledTask 10)
- [x] **8.B Security Rule ✅** — `T1566.001 - LibreOffice Macro Spawns PowerShell` (High/73, custom query)
- [x] **Saldırı tekrar → Alert tetiklendi ✅** — **3 High alert** (T1566.001 ×2 + T1071 ×1), host desktop-marie3n
- [ ] (Ops.) Ek kurallar + MITRE ATT&CK Coverage ekranı — zenginlik için
- ⚙️ Altyapı: ES OOM→6GB (#L9) + agent re-enroll (#L10) çözüldü
- **Kanıt:** `evidence/blue-kibana/`

## Faz 5 — Makineyi eski haline getirme  ⬜
**Playbook:** `docs/02-red-team.md` → "Cleanup" · **Rapor:** ataque bölümünün sonu
- [ ] Snapshot revert (yol 1) gösterildi
- [ ] Manuel geri alma scripti çalıştırıldı (yol 2)

## Faz 6 — Rapor yazımı  ✅
**Playbook:** `docs/06-report-guide.md`
- [x] **7 bölüm İngilizce rapor** yazıldı: `report/SegOff_Purple_Report.docx` (21 sayfa)
- [x] Topoloji + Kill Chain şemaları + 24 seçili ekran görüntüsü + MITRE tablosu gömülü
- [x] **İçerik zenginleştirildi** (her bölüme teknik derinlik paragrafları) + §3.2 obfuscation/base64 notu (T1027) + davranışsal AV figürü; sayfa boşlukları giderildi (bölüm sayfa-kırılımları kaldırıldı, keepNext başlıklar)
- [x] **§3.3 Delivery — GoPhish Phishing Campaign** eklendi (4 GoPhish figürü: attachment-block, email, landing, dashboard); §3.4 Initial Access ayrıldı; figürler otomatik numaralı
- [x] PDF önizleme: `report/SegOff_Purple_Report_preview.pdf`
- [ ] Kullanıcı: öğrenci numarasını doldur → Word'de gözden geçir → PDF export → Moodle

## Faz 7 — Sunum provası  ⬜
**Playbook:** `docs/07-presentation.md`
- [x] **Canlı demo snapshot alındı:** `sunum-demo-2026-07-17` (3 VM'de de, bellek dahil). Sunumda Snapshot Manager → bu snapshot'a **Go To** → her şey çalışır hâlde gelir. (Eski `saldiri-oncesi`/`temiz-*`'a dönme!)
- [ ] 15 dk slayt akışı hazır
- [ ] Canlı demo yedeği (ekran kaydı/GIF) alındı
- [ ] `docs/08-exam-qa.md` sorularına çalışıldı

---

## Açık kararlar / soru işaretleri
- **Rapor dili:** ✅ **İngilizce** (2026-07-16 kararlaştırıldı; geçen dönem grup raporuyla tutarlı).
- **Teslim tarihi:** rehberdeki tarihler (teslim 09/07/2026, sunum 10/07/2026) doğrulanacak.
- **Defender:** açık bırakıp atlatma göstermek (önerilen) mi, kapalı çalışıp anlatmak mı → Faz 2'de karar.
- **vmrun guest otomasyonu:** VM içinde interaktif olmayan komutları Claude'un çalıştırıp
  çalıştıramayacağı Faz 1'de test edilecek (VMware Tools + creds gerekir).
