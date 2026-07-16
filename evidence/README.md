# Kanıt (ekran görüntüsü) klasörü

Rapor "detalhe que permita a replicação" istiyor → **her teknik adımın yanında ekran görüntüsü**.
Dosyaları ilgili faz klasörüne, önerilen adlarla koy. Böylece rapora sırayla yerleştirmek kolay olur.

| Klasör | Faz | Ne koyulur |
|--------|-----|-----------|
| `setup/` | 1 | VMnet Host-only, ping testleri, snapshot, elastic-agent status, Kibana login, Fleet agent, GoPhish panel, msfconsole |
| `red/` | 2 | listener, msfvenom, GoPhish kampanya, e-posta, Enable Content, shell, Defender off, meterpreter, hashdump, John, scheduled task, timestomp/clearev |
| `blue-windows/` | 3 | netstat 9001, process tree 4688, PS 4104, scheduled task/run key, Defender 5001, remediation |
| `blue-kibana/` | 4 | 7 KQL sorgusu, rule oluşturma, tetiklenen alert, MITRE coverage |

**İpucu:** Windows'ta `Win+Shift+S` (Snipping), Kali'de `Flameshot` / `PrintScreen`.
Ekran kaydı yedeği (sunum için) → `demo-backup.mp4` (repoya değil, ayrı tut; büyük dosya).

Adlandırma örnekleri playbook'larda "**Kanıt:**" satırlarında verildi (ör. `71-netstat-9001.png`).
