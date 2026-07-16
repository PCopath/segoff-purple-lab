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

<!-- Yeni oturumları buraya, en üste yeni tarih açarak ekle. -->
