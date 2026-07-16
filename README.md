# SegOff Purple Lab — GoPhish + Metasploit saldırısı ve Windows/Kibana ile tespiti

**Ders:** Segurança Ofensiva (MCiber — Mestrado em Cibersegurança)
**Docente:** José Carlos Fonseca
**Tür:** Bireysel sınav projesi (2. sunum yerine geçer) · Ağırlık: %100
**Yaklaşım:** Purple Team — kendi saldırını kur, sonra kendi saldırını yakala.

Bu repo, projenin **tek referans noktası**: planı, adım adım playbook'ları, hazır saldırı/tespit
artifact'larını, kanıt (ekran görüntüsü) klasörlerini, rapor iskeletini ve — en önemlisi —
**yaptıklarımızı ve karşılaştığımız hataları/çözümlerini** kaydeden canlı bir günlük içerir.

---

## Rollerin bölüşümü (kim ne yapıyor)

| İş | Kim yapar |
|----|-----------|
| Playbook, komut, config, macro, rapor, sunum, KQL/Security Rule metinleri | **Claude** (bu repo) |
| VM'leri açmak, VMware ağını ayarlamak | Sen (Claude `vmrun` ile yardımcı olabilir) |
| Kibana / GoPhish web panelinde tıklamak, Excel'de "Enable Content" | Sen (interaktif, VM içinde) |
| Her adımın ekran görüntüsünü almak | Sen → `evidence/` klasörüne |
| Sonuçları/hataları geri bildirmek | Sen → Claude günlüğe işler |

> Claude bu Windows host'unda çalışıyor; VM'lerin **içindeki** GUI'lere (Kibana, GoPhish, Excel)
> tıklayamaz. `vmrun` ile VM açma/kapama ve VM içinde **interaktif olmayan** komut çalıştırma
> (msfvenom, systemctl kontrolü, dosya kopyalama) yapılabilir — bunu Faz 1'de test edeceğiz.

---

## Lab topolojisi (izole — Host-only 192.168.4.0/24)

| VM (.vmx) | Rol | IP (hedef) | Giriş | Üstünde ne çalışır |
|-----------|-----|-----------|-------|--------------------|
| `D:\Virtual Machines\Purple MCiber.vmx` | 🔴 Saldırgan Kali | **192.168.4.155** | kali / kali | Metasploit, msfvenom, GoPhish (kurulacak), Python HTTP, John |
| `D:\Virtual Machines\Windows 10 x64 MCiber.vmx` | 🪟 Kurban | **192.168.4.153** | test / test | Office 2016, Sysmon, Elastic Agent + Defend |
| `D:\Virtual Machines\Elastic purple.vmx` | 🔵 SIEM | **192.168.4.152** | kali / kali · Kibana: elastic / elastic | Elasticsearch + Kibana + Fleet |

> ✅ Kurulum tamamlandı: Kali statik **.155**'e çekildi, GoPhish + Metasploit hazır, kurbanda
> Elastic Agent + Sysmon çalışıyor, iki snapshot alındı (`temiz-baslangic`, `temiz-lab-hazir`).
>
> 🔑 **Initial-access vektörü:** Kurbanda MS Office **yok** → phishing eki olarak **LibreOffice Calc
> (.ods) makrosu** kullanıyoruz. Aynı MITRE (T1566.001/T1204.002/T1059.001); PowerShell'i doğuran
> süreç `EXCEL.EXE` yerine **`soffice.bin`**. Tüm detection artifact'ları buna göre güncellendi.

---

## Repo haritası

```
segoff-purple-lab/
├── README.md                  ← buradasın
├── LAB_JOURNAL.md             ← her oturumda ne yaptık (canlı günlük)
├── TROUBLESHOOTING.md         ← karşılaşılan hatalar + çözümleri
├── docs/                      ← adım adım playbook'lar (projenin beyni)
│   ├── 00-plan.md             ← faz planı + ilerleme takibi
│   ├── 01-lab-setup.md        ← 3 VM + ağ kurulumu (ŞU AN buradan başla)
│   ├── 02-red-team.md         ← saldırının tam akışı (Descrição do ataque)
│   ├── 03-blue-team-windows.md← Windows'ta tespit + saldırıyı durdurma
│   ├── 04-blue-team-kibana.md ← Kibana threat hunting + Security Rule
│   ├── 05-mitigations.md      ← önlemler (davranışsal + teknik)
│   ├── 06-report-guide.md     ← rapor bölüm bölüm ne yazılacak
│   ├── 07-presentation.md     ← 15 dk sunum planı
│   ├── 08-exam-qa.md          ← sınavda çıkabilecek sorular + cevaplar
│   └── 09-mitre-killchain.md  ← MITRE ATT&CK + Kill Chain eşleme tabloları
├── artifacts/                 ← kullanıma hazır dosyalar (komut, macro, html, rule)
│   ├── red/                   ← saldırı tarafı
│   └── blue/                  ← savunma tarafı
├── evidence/                  ← ekran görüntüleri (rapor kanıtı) — faz faz klasörler
├── report/                    ← rapor iskeleti/taslağı
└── checklists/                ← teslim öncesi kontrol listesi
```

---

## Nasıl kullanılır

1. **Plan:** `docs/00-plan.md` — hangi fazdayız, sırada ne var.
2. **Çalış:** İçinde bulunduğun fazın playbook'unu aç (`docs/01..08`), adımları uygula.
3. **Kanıtla:** Her teknik adımın ekran görüntüsünü `evidence/<faz>/` içine at.
4. **Kaydet:** Yaptığını / hata aldıysan Claude'a söyle → `LAB_JOURNAL.md` ve
   `TROUBLESHOOTING.md`'ye işlenir.
5. **Yaz:** Faz bittikçe `docs/06-report-guide.md` üzerinden rapor bölümünü doldur.

---

## Durum panosu

| Faz | Durum |
|-----|-------|
| 0. Repo + plan kurulumu | ✅ Tamam |
| 1. Lab kurulumu (ağ + 3 VM) | ✅ Tamam (3 VM .152/.153/.155, snapshot'lar, GoPhish+MSF, LibreOffice kuruldu) |
| 2. Red Team (saldırı) | ⬜ Bekliyor |
| 3. Blue Team — Windows tespit | ✅ 7.1–7.5 (C2, Sysmon soffice→ps, 4104, MyLoginTask, Defender 5007) |
| 4. Blue Team — Kibana tespit + Rule | ✅ 8.A (4 KQL) + 8.B Security Rule → Alert tetiklendi |
| 5. Makineyi eski haline getirme | ⬜ Bekliyor |
| 6. Rapor yazımı | ✅ `report/SegOff_Purple_Report.docx` (İngilizce, 19 sayfa, şemalar+görüntüler) |
| 7. Sunum provası | ⬜ Bekliyor (docs/07 + docs/08 hazır) |

Güncel ayrıntılı durum: `docs/00-plan.md`.

---

## ⚠️ Etik / kapsam

Tüm saldırı adımları **yalnızca kendi izole lab VM'lerinde** çalıştırılır. Ağ Host-only'dır;
kurban makine gerçek ağa/internete çıkmaz. Bu bir eğitim/ders projesidir; amaç saldırıyı öğrenip
onu **tespit etmeyi** göstermektir (Purple Team). Phishing landing page'i bilinçli olarak
**farkındalık/eğitim** temalı tutulur (gerçek bir kurumu taklit etmez).
