# Rapor taslağı / iskelet

> Bunu doldurarak ilerle; faz bitince ilgili bölümü yaz. Son hâli PDF'e çevrilecek (Word/Markdown→PDF).
> Detaylı "ne yazılacak" için: `docs/06-report-guide.md`. Dil: [ ] İngilizce  [ ] Portekizce (birini seç, tutarlı ol).

---

## Capa
- Título: _Ataque com GoPhish e Metasploit e a sua Deteção com Windows e Kibana_
- Nome + número: **[AD SOYAD] — [NUMARA]**
- Unidade Curricular: Segurança Ofensiva (MCiber)
- Docente: José Carlos Fonseca
- Data: **[TARİH]**

## 1. Introdução
_(Özet: Kali→Windows GoPhish+Meterpreter saldırısı, sonra Windows+Kibana tespiti. Purple Team.
MITRE ATT&CK + Cyber Kill Chain çerçevesi. ~yarım sayfa.)_

## 2. Setup do Laboratório
_(Topoloji diyagramı + 3 VM tablosu. Host-only 192.168.4.0/24. Elastic Agent/Fleet.
Ekranlar: ip a, Kibana, Fleet enrolled agent.)_ → `docs/01`, `docs/09`, `evidence/setup/`

## 3. Descrição do ataque (GoPhish + Metasploit)
_(Kill chain sırasıyla 5.1–5.9. Her adım: ne + tam komut + ekran + MITRE + Kill Chain.
Sonda rastro temizleme + makineyi eski haline getirme.)_ → `docs/02`, `evidence/red/`

## 4. Deteção no Windows
_(7.1–7.6 ayrı alt başlıklar. "Birden fazla yol": netstat + Event Viewer + Autoruns +
Get-MpComputerStatus. Saldırıyı sonlandırma.)_ → `docs/03`, `evidence/blue-windows/`

## 5. Deteção no Kibana
_(Discover threat hunting KQL + ekranlar; Security Rule adım adım + tetiklenen alert +
MITRE coverage. En az 1 kural.)_ → `docs/04`, `evidence/blue-kibana/`

## 6. Recomendações / Mitigação
_(Davranışsal + teknik önlemler; katmanlı savunma diyagramı.)_ → `docs/05`

## 7. Conclusão
_(1 sayfa: gizleme kolay ama iz bırakır; katmanlı savunma + merkezi tespit; Purple Team değeri.)_

---
### Ekler
- MITRE ATT&CK teknik tablosu → `docs/09`
- Kill Chain eşleme tablosu → `docs/09`
