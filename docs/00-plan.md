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

## Faz 1 — Lab kurulumu  ⬜
**Playbook:** `docs/01-lab-setup.md` · **Rapor bölümü:** Setup do Laboratório
- [ ] VMware ağı Host-only 192.168.4.0/24 (VMnet1) ayarlandı
- [ ] 3 VM bu ağa bağlandı ve açıldı
- [ ] Saldırgan Kali IP'si .155'e çekildi (çakışma çözüldü)
- [ ] `ping` testleri OK (Kali↔Windows↔Kibana birbirini görüyor)
- [ ] Windows kurbanda **`temiz-baslangic` snapshot** alındı
- [ ] Elastic Agent healthy, Kibana Discover'da Windows logları görünüyor
- [ ] GoPhish kuruldu ve panel açılıyor
- [ ] Metasploit çalışıyor (`msfconsole -q`)
- **Kanıt:** `evidence/setup/` (ip a, ipconfig, ping, Kibana açılış, Fleet enrolled agent, GoPhish panel)

## Faz 2 — Red Team (saldırı)  ⬜
**Playbook:** `docs/02-red-team.md` · **Rapor bölümü:** Descrição do ataque
- [ ] 5.1 Listener kuruldu (multi/handler, migrate)
- [ ] 5.2 Payload üretildi (msfvenom reverse.exe) + HTTP servis
- [ ] 5.3 GoPhish kampanyası hazır (5 parça) ve launch edildi
- [ ] 5.4 Initial Access — kurban makroyu açtı (T1566.001)
- [ ] 5.5 AV Evasion gösterildi (obfuscation / Set-MpPreference)
- [ ] 5.6 Meterpreter oturumu açıldı (:9001)
- [ ] 5.7 Post-exploitation — hashdump + John ile kırma
- [ ] 5.8 Persistence — Scheduled Task (+ alternatifler)
- [ ] 5.9 Rastro gizleme — timestomp / clearev
- **Kanıt:** `evidence/red/` (her adımın ekranı)

## Faz 3 — Blue Team / Windows tespit  ⬜
**Playbook:** `docs/03-blue-team-windows.md` · **Rapor bölümü:** Deteção no Windows
- [ ] 7.1 Şüpheli ağ bağlantısı (netstat/Get-NetTCPConnection → 9001/4443)
- [ ] 7.2 Process ağacı (EXCEL→explorer→powershell)
- [ ] 7.3 PowerShell log (Event 4104/4103)
- [ ] 7.4 Persistence tespiti (ScheduledTask + Run key)
- [ ] 7.5 Defender kapatma tespiti (Event 5001/5007)
- [ ] 7.6 Saldırıyı sonlandırma (kill + kaldır + Defender aç)
- **Kanıt:** `evidence/blue-windows/`

## Faz 4 — Blue Team / Kibana tespit + Security Rule  ⬜  ← **puanın büyük kısmı**
**Playbook:** `docs/04-blue-team-kibana.md` · **Rapor bölümü:** Deteção no Kibana
- [ ] 8.A Discover threat hunting (6 KQL sorgusu + ekranlar)
- [ ] 8.B En az 1 Security Rule oluşturuldu (ana: T1566.001 makro)
- [ ] Ek 2 kural (Scheduled Task + Defender disable) — coverage için
- [ ] Saldırı tekrar → Alert tetiklendi (ekran)
- [ ] MITRE ATT&CK Coverage ekranı (kural "Enabled")
- **Kanıt:** `evidence/blue-kibana/`

## Faz 5 — Makineyi eski haline getirme  ⬜
**Playbook:** `docs/02-red-team.md` → "Cleanup" · **Rapor:** ataque bölümünün sonu
- [ ] Snapshot revert (yol 1) gösterildi
- [ ] Manuel geri alma scripti çalıştırıldı (yol 2)

## Faz 6 — Rapor yazımı  ⬜
**Playbook:** `docs/06-report-guide.md`
- [ ] 7 bölüm dolduruldu, her adımda MITRE + Kill Chain etiketi + ekran görüntüsü
- [ ] `report/` içinde taslak → PDF

## Faz 7 — Sunum provası  ⬜
**Playbook:** `docs/07-presentation.md`
- [ ] 15 dk slayt akışı hazır
- [ ] Canlı demo yedeği (ekran kaydı/GIF) alındı
- [ ] `docs/08-exam-qa.md` sorularına çalışıldı

---

## Açık kararlar / soru işaretleri
- **Rapor dili:** varsayılan **İngilizce** (geçen dönem grup raporu İngilizceydi ve kabul gördü).
  Portekizce de olur — tercih netleşince buraya yaz.
- **Teslim tarihi:** rehberdeki tarihler (teslim 09/07/2026, sunum 10/07/2026) doğrulanacak.
- **Defender:** açık bırakıp atlatma göstermek (önerilen) mi, kapalı çalışıp anlatmak mı → Faz 2'de karar.
- **vmrun guest otomasyonu:** VM içinde interaktif olmayan komutları Claude'un çalıştırıp
  çalıştıramayacağı Faz 1'de test edilecek (VMware Tools + creds gerekir).
