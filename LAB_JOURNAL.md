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

<!-- Yeni oturumları buraya ekle. -->
