# 04 — BLUE TEAM: Kibana tespit + Security Rule (Faz 4)

**Rapor bölümü:** *Deteção no Kibana* — **puanın büyük kısmı burada.**
İki iş: (A) Discover ile threat hunting (KQL), (B) **en az 1 Security Rule** (otomatik tespit).
Kibana: `https://192.168.4.152:5601` · `elastic / elastic`.

> Hazır sorgular: `artifacts/blue/kibana-hunting-kql.md`. Rule metinleri: `artifacts/blue/kibana-rules/`.
> Kanıt: `evidence/blue-kibana/`.

---

## 8.A — Threat Hunting (Discover)
Kibana ☰ > **Discover** > veri görünümü `logs-*` (veya `winlogbeat-*`) > zaman aralığını saldırı
zamanına ayarla. Sorguları sırayla dene; **her birinin ekran görüntüsünü al**.

| Aşama (MITRE) | KQL sorgusu | Ne bulur |
|----------------|-------------|----------|
| Phishing makro (T1566.001) | `winlog.event_id:1 and process.name:powershell.exe and process.parent.name:soffice.bin` | LibreOffice'in powershell doğurması (makro) |
| PowerShell exec (T1059.001) | `process.name:powershell.exe and (process.command_line:*Hidden* or process.command_line:*EncodedCommand*)` | Gizli / base64 (-enc) PowerShell |
| C2 bağlantısı | `destination.port:9001 or destination.port:4443` | Reverse shell trafiği |
| Payload indirme (T1105) | `process.command_line:*Invoke-WebRequest* or process.command_line:*DownloadString*` | reverse.exe/abc.ps1 çekme |
| Scheduled Task (T1053.005) | `process.name:powershell.exe and process.command_line:*Register-ScheduledTask*` | Persistence |
| Defender kapatma (T1562.001) | `process.command_line:*DisableRealtimeMonitoring*` | AV devre dışı |
| Credential dumping | `process.command_line:*hashdump* or event.action:*credential*` | Kimlik çalma |

**Kanıt:** her sorgu için `evidence/blue-kibana/8a-<aşama>.png`.

---

## 8.B — Security Rule oluşturma (adım adım)
Ana kural: **phishing makro tespiti (T1566.001)**.

1. Kibana ☰ > **Security > Rules > Detection rules (SIEM)**.
2. Sağ üst **Create new rule**.
3. **Rule type: Custom query** (varsayılan). Aşağı kaydır.
4. **Index patterns:** varsayılanları bırak (`logs-*`, `winlogbeat-*`, `endgame-*`).
5. **Custom query:**
   ```
   winlog.event_id: 1 and process.name: powershell.exe and process.parent.name: soffice.bin
   ```
   (event_id 1, adı powershell.exe ve onu **soffice.bin** (LibreOffice) başlattı — makronun çok tipik,
   nadir izi. Office olsaydı: `process.name: explorer.exe ... process.parent.name: EXCEL.EXE`.)
6. **Continue.**
7. **About rule:**
   - Name: `T1566.001 - Phishing Spearphishing Attachment`
   - Description: `Deteção de execução de macro maliciosa: soffice.bin (LibreOffice) cria powershell.exe`
   - Severity: **High** · Risk score: **73**
8. **Advanced > MITRE ATT&CK:** Tactic = Initial Access (TA0001), Technique = Phishing (T1566),
   Sub-technique = Spearphishing Attachment (T1566.001).
9. **Continue > Schedule:** Runs every **5 minutes**, look-back **5 dakika**.
10. **Continue > Rule actions** (ops.) > **Create & enable rule**.
11. **Enable** et.
12. **Doğrulama:** saldırıyı tekrar çalıştır → **Security > Alerts**'te kural tetiklendi → ekran görüntüsü.
13. **Security > Rules > MITRE ATT&CK Coverage**: Initial Access altında kuralın "Enabled" görünsün.

**Kanıt:** `evidence/blue-kibana/8b-rule-created.png`, `8b-alert-triggered.png`, `8b-mitre-coverage.png`

---

## Ek kurallar (not için 2-3 kural → coverage zenginleşir)
```
# Persistence — Scheduled Task (T1053.005)
process.name: powershell.exe and process.command_line: *Register-ScheduledTask*

# Defense Evasion — Defender kapatma (T1562.001)
process.command_line: *Set-MpPreference* and process.command_line: *DisableRealtimeMonitoring*

# C2 — reverse shell portu
destination.port: (9001 or 4443 or 4444)
```

---
## ✅ Faz 4 çıkış kriteri
- [ ] 7 KQL sorgusunun ekran görüntüsü.
- [ ] Ana kural (T1566.001) oluşturuldu + **tetiklenen alert** ekranı.
- [ ] En az 2 ek kural (farklı Tactic) → MITRE Coverage ekranı.
