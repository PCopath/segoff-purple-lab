# 06 — Rapor Yazım Rehberi (Faz 6)

Hocanın istediği **bölüm sırası** ve her birine ne yazacağın. Değerlendirme büyük ölçüde bu
başlıkların ne kadar iyi doldurulduğuna bakıyor (ağırlık %100).
Taslak iskeleti: `report/report-outline.md`.

> **Altın kural:** her teknik iddianın yanında **ekran görüntüsü** (kanıt). Rapor
> *"detalhe que permita a replicação"* istiyor → okuyan senin adımlarını tekrarlayıp aynı sonucu almalı.
> **Dil:** tercihen İngilizce (geçen dönem grup raporuyla tutarlı) veya Portekizce — **tutarlı ol**.

| # | Bölüm | Ne içermeli | Repo kaynağı |
|---|-------|-------------|--------------|
| 1 | **Capa** | Başlık, ad+numara, tarih, ders (Segurança Ofensiva – MCiber), docente José Fonseca | — |
| 2 | **Introdução** | İşin özeti + amaç; Purple Team yaklaşımı; MITRE ATT&CK + Kill Chain çerçevesi | README |
| 3 | **Setup do Laboratório** | Topoloji diyagramı + 3 VM tablosu (rol/yazılım/IP/kimlik); VMware Host-only; Elastic/Fleet kurulumu | `docs/01`, `docs/09` |
| 4 | **Descrição do ataque** | Bölüm 5 tamamı, kill chain sırasıyla; her adım: ne+komut+ekran+MITRE+KillChain; sonda rastro temizleme | `docs/02` |
| 5 | **Deteção no Windows** | Her tespit yolu ayrı alt başlık (ağ, process ağacı, PS log, persistence, Defender) + saldırıyı sonlandırma | `docs/03` |
| 6 | **Deteção no Kibana** | Discover threat hunting (KQL+ekran) + Security Rule (adım adım + tetiklenen alert + MITRE coverage) | `docs/04` |
| 7 | **Recomendações / Mitigação** | Davranışsal + teknik önlemler | `docs/05` |
| 8 | **Conclusão** (1 sayfa) | Ne öğrendin: gizleme kolay ama iz bırakır; katmanlı savunma + merkezi tespit; Purple Team değeri | — |

### Zorunlu çerçeveler (unutma)
- Her saldırı adımını **MITRE ATT&CK** (Tactic + Technique ID) ile etiketle → `docs/09` tablosu.
- Saldırıyı **Cyber Kill Chain**'e oturt.
- Tespit birden fazla yolla yapılabiliyorsa **hepsini** anlat.
- Windows'ta **saldırıyı nasıl durduracağını** yaz (§7.6).
- Kibana'da **otomatik tespit eden Security Rule** oluştur (§8.B).

### Yazım akışı (önerilen)
Her faz biter bitmez o bölümü yaz — sonda birikmesin. `evidence/` klasöründeki ekran görüntülerini
sırayla yerleştir, altına 1-2 cümle + MITRE etiketi. En son Capa + Introdução + Conclusão.
