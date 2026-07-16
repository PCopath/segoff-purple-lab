# 09 — MITRE ATT&CK + Cyber Kill Chain eşleme (rapor tabloları)

Raporda ve sunumda **her saldırı adımını** bu iki modele etiketle. Aşağıdaki tabloları rapora
doğrudan koyabilirsin.

---

## Lockheed Martin Cyber Kill Chain — bizim projede

| # | Aşama | Bu projede ne yapıyoruz |
|---|-------|-------------------------|
| 1 | Reconnaissance | Hedef e-posta/kullanıcı belirleme (GoPhish hedef listesi) |
| 2 | Weaponization | msfvenom ile payload + makrolu Excel / obfuscated PowerShell |
| 3 | Delivery | GoPhish ile phishing e-postası + zararlı ek / landing link |
| 4 | Exploitation | Kurban dosyayı açıp makroyu çalıştırır → kod yürütülür |
| 5 | Installation | Scheduled Task / Run key / netcat ile persistence |
| 6 | Command & Control | Meterpreter reverse shell (Kali listener'a bağlanır) |
| 7 | Actions on Objectives | hashdump, password cracking, dosya/ekran çalma |

> Savunmanın mantığı: bir aşamayı kesersen zincir kırılır. En ucuz kırılma noktası
> **Delivery/Exploitation** (makroları kapat + kullanıcı eğitimi).

---

## MITRE ATT&CK — kullanılan teknikler (rapor tablosu)

| Tactic | Technique | ID | Bizde karşılığı |
|--------|-----------|----|-----------------|
| Initial Access | Phishing: Spearphishing Attachment | **T1566.001** | GoPhish + makrolu ek |
| Execution | User Execution: Malicious File | **T1204.002** | Kurban Excel'i açıp makroyu etkinleştirir |
| Execution | Command & Scripting: PowerShell | **T1059.001** | Makro PowerShell reverse shell çalıştırır |
| Defense Evasion | Impair Defenses: Disable/Modify Tools | **T1562.001** | `Set-MpPreference -DisableRealtimeMonitoring` |
| Defense Evasion | Obfuscated Files or Information | **T1027** | String parçalama / Invoke-Obfuscation |
| Defense Evasion | Masquerading | **T1036** | Shellter ile putty.exe içine enjekte |
| Defense Evasion | Indicator Removal: Timestomp | **T1070.006** | `timestomp` |
| Defense Evasion | Indicator Removal: Clear Windows Event Logs | **T1070.001** | `clearev` |
| Command & Control | Application Layer Protocol | **T1071** | Meterpreter reverse_tcp |
| Command & Control | Ingress Tool Transfer | **T1105** | `Invoke-WebRequest ... reverse.exe` |
| Persistence | Scheduled Task/Job | **T1053.005** | `Register-ScheduledTask MyLoginTask` |
| Persistence | Boot/Logon Autostart: Registry Run Key | **T1547.001** | `reg add ...\CurrentVersion\Run` |
| Credential Access | OS Credential Dumping: SAM | **T1003.002** | Meterpreter `hashdump` + John |

> 📌 **Kibana ana kuralın** T1566.001'i hedefler (EXCEL.EXE → explorer.exe). Hocanın kendi
> Detection Rules dokümanı da makro tespitini bu ID ile etiketliyor.

---

## Adım → Kill Chain → MITRE hızlı eşleme (playbook başlıklarıyla)

| Playbook adımı | Kill Chain | MITRE |
|----------------|-----------|-------|
| 5.1 Listener | C2 | T1071 |
| 5.2 Payload üretimi | Weaponization | T1105 |
| 5.3 GoPhish kampanyası | Delivery | T1566.001 |
| 5.4 Initial Access (makro) | Delivery→Exploitation | T1566.001 + T1204.002 + T1059.001 |
| 5.5 AV Evasion | Defense Evasion | T1562.001 / T1027 |
| 5.6 Meterpreter | Installation + C2 | T1105 |
| 5.7 hashdump + John | Actions on Objectives | T1003.002 |
| 5.8 Persistence | Installation | T1053.005 / T1547.001 |
| 5.9 Rastro gizleme | Defense Evasion | T1070.006 / T1070.001 |
