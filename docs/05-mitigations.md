# 05 — Önlemler / Mitigação (Faz 6 rapor bölümü)

Hocanın açık isteği: *"medidas, comportamentais e técnicas, que se devem tomar para evitar esse
tipo de ataque"*. İkiye ayır.

## Davranışsal (kullanıcı / organizasyon)
- **Phishing farkındalık eğitimi**: bilinmeyen ekleri açmama, "Enable Content"e basmama.
- **Raporlama kültürü**: şüpheli e-postayı SOC'a bildirme.
- **Gönderici doğrulama**: aciliyet/korku taktiklerine (fatura, hesap kapanıyor) karşı temkin.

## Teknik
- **Makroları kapat**: Office "Disable all macros with notification" veya GPO ile engelle;
  internetten gelen dosyalarda **Mark-of-the-Web + Protected View**.
- **PowerShell sıkılaştırma**: Constrained Language Mode; **Script Block Logging (Event 4104)** açık;
  imzasız script engelle (**AppLocker/WDAC**).
- **EDR/AV**: Elastic Defend / Defender + **Tamper Protection** (kapatılmayı engeller — 5.5'i bozar).
- **Ağ segmentasyonu + egress filtreleme**: bilinmeyen portlara (9001/4443) çıkışı firewall'da engelle.
- **En az ayrıcalık (least privilege)**: kullanıcı admin olmasın → hashdump/persistence zorlaşır.
- **Merkezi loglama + SIEM (Elastic)**: olayları korele et, otomatik kurallarla alert (bizim yaptığımız).
- **ASR kuralı**: "**Block Office from creating child processes**" → 5.4 makro zincirini kırar.

## Önleme katmanları (rapor diyagramı)
```
👤 İnsan (eğitim) → 📧 E-posta (filtre+ek tarama) → 💻 Endpoint (makro kapat+ASR+EDR)
→ 🌐 Ağ (egress filtre+segment) → 📊 SIEM (tespit+alert)
```

> Kill Chain bağlantısı: her önlem bir aşamayı kırar. Eğitim+makro engeli = Delivery/Exploitation;
> ASR = Installation; egress filtre = C2. **Katmanlı savunma = birden çok kırılma noktası.**
