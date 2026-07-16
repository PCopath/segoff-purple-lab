# 01 — Lab Kurulumu (Faz 1)

**Amaç:** 3 VM izole Host-only ağda birbirini görsün, Kibana log alsın, GoPhish + Metasploit hazır olsun.
**Rapor bölümü:** *Setup do Laboratório*.
**Sıra:** A) VMware ağı → B) Windows kurban → C) Elastic/Kibana SIEM → D) Saldırgan Kali.

> Her adımın **ekran görüntüsünü** `evidence/setup/` içine at. Rapor "replikasyon" istiyor.

---

## A — VMware ağ ayarı (en kritik ilk adım)

> 🧭 **Bu labdaki GERÇEK durum (2026-07-16 tespit edildi):** Rehber "VMnet1'i Host-only yapıp
> 192.168.4.0 ver" diyor. Ama senin kurulumunda bu iş **zaten yapılmış, farklı yerde**:
> - **VMnet8 (NAT) = `192.168.4.0/24`** (gateway `192.168.4.1`, DHCP `.128–.254`). Proje subnet'i bu.
> - VMnet1 (Host-only) = `192.168.17.0/24` — **farklı subnet, ellemeyeceğiz.**
> - 3 VM de `ethernet0.connectionType = "nat"` → yani hepsi VMnet8'de, hem birbirini görüyor
>   hem internete çıkıyor.
>
> **Sonuç:** Kurulum fazında **hiçbir ağ değişikliği yapma** — NAT/VMnet8 tam istediğimiz gibi
> (192.168.4.0/24 + internet, GoPhish `apt install` için gerekli). Rehberdeki "VMnet1'i Host-only
> yap" adımını **atla**; aksi halde çalışan kurulumu bozarsın.
>
> **İnternet izolasyonu (rehberin "kurban internete çıkmasın" isteği):** Bunu **saldırı fazına
> (Faz 2) kadar erteliyoruz.** O an için seçenek: VMnet8 NAT'ın host/fiziksel ağ bağlantısını
> geçici kapatmak, ya da saldırı boyunca izolasyonu raporda "gerçek senaryoda böyle yapılır"
> diye belirtmek. Kararı Faz 2 başında vereceğiz.

**Şimdi yapılacak (sadece doğrulama):**
1. Her VM açılınca içine gir, gerçek IP'yi doğrula: Kali/Linux `ip a`, Windows `ipconfig`.
   (Beklenen: Elastic `.152`, Windows `.153`, Kali → `.155` yapılacak. Farklıysa şemayı ona göre güncelleriz.)
2. Bağlantı testi: Kali'den `ping 192.168.4.153` (Windows), Windows'tan `ping 192.168.4.152` (Kibana). Cevap gelmeli.
3. Cevap gelmezse → `TROUBLESHOOTING.md #K3` (Windows Firewall ICMP).

> ⚠️ Windows ping'e cevap vermezse → Firewall ICMP. Bkz. `TROUBLESHOOTING.md #K3`.

**VM'leri açmak (Claude host'tan `vmrun` ile yardımcı olabilir):**
```powershell
$vmrun = "C:\Program Files (x86)\VMware\VMware Workstation\vmrun.exe"
& $vmrun -T ws start "D:\Virtual Machines\Elastic purple.vmx"
& $vmrun -T ws start "D:\Virtual Machines\Windows 10 x64 MCiber.vmx"
& $vmrun -T ws start "D:\Virtual Machines\Purple MCiber.vmx"
& $vmrun list          # çalışan VM'leri göster
```

**Kanıt:** `evidence/setup/01-vmnet-hostonly.png`, `02-ping-kali-to-win.png`, `03-ping-win-to-kibana.png`.

---

## B — Windows 10/11 kurban makinesi

1. VM'i aç, **test / test** ile gir.
2. Office kurulu olmalı (makro senaryosu için Excel/Word).
3. **SNAPSHOT AL!** → VMware > VM > Snapshot > Take Snapshot, ad: **`temiz-baslangic`**.
   Saldırıdan sonra tek tıkla bu hale döneceğiz (Faz 5). *Bunu atlama.*
   ```powershell
   & $vmrun -T ws snapshot "D:\Virtual Machines\Windows 10 x64 MCiber.vmx" "temiz-baslangic"
   ```
4. Elastic Agent kurulu mu:
   `C:\Program Files\Elastic\Agent\elastic-agent.exe status` → `Healthy` bekliyoruz.
5. Defender kararı (Faz 2'de kesinleşecek): **Önerilen** → Defender açık bırak, saldırıda atlatma göster
   (obfuscation + `Set-MpPreference`). Böylece "AV evasion" başlığını gerçekten kanıtlarsın.

**Kanıt:** `evidence/setup/04-win-snapshot.png`, `05-elastic-agent-status.png`.

---

## C — Elastic Stack + Kibana (SIEM / Blue Team)

Hazır geliyor; çoğunlukla **çalıştığını doğrulamak**.

1. VM'i aç, **kali / kali** ile gir.
2. Tarayıcı: `https://192.168.4.152:5601` (sertifika uyarısını kabul et).
3. Kibana girişi: **elastic / elastic**.
4. Sol menü ☰ > **Security > Rules** açılıyorsa Elastic çalışıyor.
5. Servisler kapalıysa terminalde:
   ```bash
   sudo systemctl status elasticsearch
   sudo systemctl status kibana
   sudo systemctl start elasticsearch kibana   # kapalıysa
   ```

**Windows kurbanı Elastic'e bağlama (loglar akmıyorsa):**
1. Kibana ☰ > **Management > Fleet**. Bir Agent Policy olmalı (ör. "Windows Policy").
2. **Integrations > Elastic Defend > Add** → Existing hosts > policy: Windows Policy > kaydet.
   (Elastic Defend = EDR; process/ağ/dosya olaylarını toplar → tespitlerimizin veri kaynağı.)
3. **Fleet > Agents > Add agent** → policy seç → Windows kurulum komutunu kopyala.
4. Windows'ta **Administrator PowerShell**'de o `elastic-agent install ...` komutunu çalıştır. Ajan `Healthy` olmalı.
5. Doğrula: Kibana > **Discover** > veri görünümü `logs-*` > birkaç dk içinde Windows olayları düşmeli.

> Sysmon: `winlog.event_id: 1` (process creation) tespitlerin temeli. Kurbanda kuruluysa harika.
> Log gelmiyorsa → `TROUBLESHOOTING.md #K6`.

**Kanıt:** `evidence/setup/06-kibana-login.png`, `07-fleet-agent-healthy.png`, `08-discover-logs.png`.

---

## D — Saldırgan Kali (GoPhish + Metasploit)

Bu makine "silah deposu". Fabrika IP'si .152 ile gelir → **önce .155'e çek**.

**1) IP çakışmasını çöz (.152 → .155):**
GUI'den NetworkManager ile statik IP ver, veya terminalde geçici:
```bash
ip a                                        # mevcut arayüz adını gör (ör. eth0)
sudo ip addr flush dev eth0
sudo ip addr add 192.168.4.155/24 dev eth0
sudo ip link set eth0 up
ip a                                        # 192.168.4.155 doğrula
```
Kalıcı için NetworkManager: `nmcli con mod <con> ipv4.addresses 192.168.4.155/24 ipv4.method manual && nmcli con up <con>`.

**2) Metasploit — zaten kurulu, test et:**
```bash
msfconsole -q      # açılınca:  exit
```

**3) GoPhish kurulumu:**
```bash
sudo apt update
sudo apt install gophish -y
```
Repo/keyring hatası alırsan → `TROUBLESHOOTING.md #K2`.

**4) GoPhish'i dışarıdan erişilebilir yap:**
```bash
sudo nano /etc/gophish/config.json
# admin_server.listen_url:  "127.0.0.1:3333"  →  "0.0.0.0:3333"
```

**5) GoPhish'i başlat:**
```bash
sudo gophish        # veya paketin verdiği gophish-start
```
İlk açılışta terminalde **geçici admin şifresi** basılır — **not al**. Panel: `https://192.168.4.155:3333`
(kullanıcı `admin`). İlk girişte şifreyi değiştir. Erişemezsen → `TROUBLESHOOTING.md #K5`.

**6) Payload servis dizini (ileride kullanacağız):**
```bash
mkdir -p ~/Desktop/meta && cd ~/Desktop/meta
python3 -m http.server 80      # payload'ları kurbana buradan serviyoruz
```

**Kanıt:** `evidence/setup/09-kali-ip-155.png`, `10-msfconsole.png`, `11-gophish-panel.png`.

---

## ✅ Faz 1 çıkış kriteri
- [ ] 3 VM ayakta, ping OK, izole ağda.
- [ ] Windows `temiz-baslangic` snapshot alındı.
- [ ] Kibana Discover'da Windows logları görünüyor.
- [ ] GoPhish paneli açılıyor, Metasploit çalışıyor.
- [ ] Bütün ekran görüntüleri `evidence/setup/` içinde.

Bittiğinde → `docs/00-plan.md` Faz 1 kutucuklarını işaretle, bana haber ver, **Faz 2**'ye geçelim.
