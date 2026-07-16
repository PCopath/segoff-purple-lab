# 07 — 15 Dakikalık Sunum Planı (Faz 7)

Hocanın istediği: saldırıyı ve tespitini **canlı göster**. Zaman bütçesi:

| Dakika | Bölüm | İçerik |
|--------|-------|--------|
| 0–2 | **Giriş** | Amaç + topoloji + Kill Chain/MITRE çerçevesi |
| 2–4 | Red Team (demo) | GoPhish kampanyası + phishing e-posta |
| 4–7 | Red Team (demo) | Kurban makroyu açar → Meterpreter oturumu |
| 7–8 | Red Team (demo) | Persistence + hashdump göster |
| 8–10 | Blue Team (demo) | Windows'ta iz avı (netstat / Event Viewer) |
| 10–13 | Blue Team (demo) | **Kibana Discover + Security Rule alert** (en etkileyici an) |
| 13–15 | **Kapanış** | Önlemler + sonuç |

## İpuçları
- **Canlı demo riski:** her şeyi önceden çalışır bırak; snapshot'lar hazır. Demo çökerse diye
  **ekran kaydı / GIF yedeği** olsun → `evidence/` içine `demo-backup.mp4` koy.
- Konuşurken **her adımı etiketle**: "bu Kill Chain'de X, MITRE'de T-numarası" — hoca bunu duymak istiyor.
- Blue Team'de **Security Rule'un alert ürettiğini canlı göster** — zirve nokta.
- **2 pencere hazır:** (1) saldırgan Kali (msfconsole + GoPhish), (2) Kibana Alerts.
- Sınavda tartışma olacak → `docs/08-exam-qa.md` sorularına önceden çalış.

## Sunum öncesi kontrol
- [ ] 3 VM açık ve snapshot'lı, ağ çalışıyor.
- [ ] Listener + GoPhish kampanyası önceden hazır (demo'da sadece launch).
- [ ] Kibana kuralı enabled, Alerts sekmesi açık.
- [ ] Yedek ekran kaydı hazır.
- [ ] Slaytlar: topoloji, MITRE tablosu, kill chain, önlem katmanları diyagramları.
