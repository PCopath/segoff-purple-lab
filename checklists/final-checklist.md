# Teslim öncesi kontrol listesi

Rehberin son sayfasındaki liste + repo'ya uyarlanmış hâli. Hepsi ✅ olunca teslime hazırsın.

- [ ] 3 VM ayakta, Host-only ağda birbirini görüyor (ping OK)
- [ ] Windows kurbanda `temiz-baslangic` snapshot alındı
- [ ] Elastic Agent + Defend kurulu, Kibana log alıyor (Discover'da görünüyor)
- [ ] GoPhish çalışıyor, kampanya hazır ve launch edildi
- [ ] msfconsole listener + msfvenom payload hazır
- [ ] Saldırı baştan sona replike edildi, **her adımın ekran görüntüsü** alındı (`evidence/red/`)
- [ ] Windows tespit adımları (7.1–7.6) denendi + ekran görüntüsü (`evidence/blue-windows/`)
- [ ] Kibana'da **en az 1 Security Rule** + tetiklenen alert görüntüsü (`evidence/blue-kibana/`)
- [ ] Makine eski haline getirildi (snapshot + manuel yol gösterildi)
- [ ] Rapor **7 bölüm** halinde yazıldı, MITRE + Kill Chain etiketleri eklendi
- [ ] Sunum prova edildi, **demo yedeği (ekran kaydı)** hazır
- [ ] `LAB_JOURNAL.md` ve `TROUBLESHOOTING.md` güncel (rapordaki "sorun-çözüm" anlatısı için)

## Değerlendirme kendini-kontrol (hocanın zorunlulukları)
- [ ] Her saldırı adımı MITRE ATT&CK (Tactic + Technique ID) ile etiketli
- [ ] Saldırı Cyber Kill Chain'e oturtuldu
- [ ] Tespitin birden fazla yolu anlatıldı
- [ ] Windows'ta saldırıyı durdurma gösterildi
- [ ] Kibana'da otomatik Security Rule oluşturuldu
- [ ] "Replikasyon" seviyesinde komut detayı var
- [ ] Makineyi eski haline getirme adımları yazıldı
