# Sorun Giderme Günlüğü (Troubleshooting)

Karşılaşılan her hata + **nasıl çözdüğümüz** buraya. Rapor ve sunumda "şu sorunu şöyle çözdüm"
demek puan/güven kazandırır. Format:

```
### #<id> — <kısa başlık>   [faz]
**Belirti:** ne oldu / hata mesajı
**Neden:** kök sebep
**Çözüm:** adımlar / komut
**Durum:** ✅ çözüldü / ⏳ açık
```

---

## Bilinen tuzaklar (rehberden — proaktif, henüz yaşanmadı)

Bunlar rehberde/Discord'da geçmişte yaşanmış; muhtemelen bizde de çıkar. Çıkınca yukarı taşıyıp
"yaşandı" olarak işaretleyeceğiz.

### #K1 — Saldırgan Kali IP çakışması (.152)   [Faz 1]
**Belirti:** Sade Kali fabrika ayarında 192.168.4.152 ile gelir → Elastic makinesiyle çakışır.
**Neden:** İki VM aynı statik/DHCP IP'de.
**Çözüm:** Saldırgan Kali'de IP'yi 192.168.4.155'e çek (bkz. `docs/01-lab-setup.md` → D bölümü).
Ağ yöneticisinden veya `nmcli` / `ip addr` ile.
**Durum:** ⏳ Faz 1'de ele alınacak.

### #K2 — GoPhish apt kurulumunda repo/keyring hatası   [Faz 1]
**Belirti:** `sudo apt install gophish` → repo imza/anahtar hatası.
**Neden:** Kali archive keyring eskimiş.
**Çözüm:**
```bash
sudo wget https://archive.kali.org/archive-keyring.gpg -O /usr/share/keyrings/kali-archive-keyring.gpg
sudo nano /etc/apt/sources.list   # kali-rolling satırı doğru mu
sudo apt-get update && sudo apt install gophish -y
```
**Durum:** ⏳ Faz 1.

### #K3 — Windows ping'e cevap vermiyor   [Faz 1]
**Belirti:** Kali'den `ping 192.168.4.153` cevapsız.
**Neden:** Windows Firewall ICMP echo'yu blokluyor.
**Çözüm:** Lab testi için ICMP'ye izin ver (yönetici PowerShell):
`New-NetFirewallRule -DisplayName "Allow ICMPv4-In" -Protocol ICMPv4 -IcmpType 8 -Direction Inbound -Action Allow`
Test bitince saldırı senaryosuna göre Firewall/Defender durumunu ayarla.
**Durum:** ⏳ Faz 1.

### #K4 — Ham msfvenom payload Defender'a yakalanıyor   [Faz 2]
**Belirti:** `reverse.exe` indirilir indirilmez Defender siler.
**Neden:** Bilinen imza.
**Çözüm:** (a) Önce obfuscated PowerShell reverse shell ile bağlan, `Set-MpPreference
-DisableRealtimeMonitoring $true` yap, sonra reverse.exe indir; VEYA (b) Shellter ile meşru bir
PE'ye enjekte et (T1027/T1036). Detay: `docs/02-red-team.md` §5.2/5.5.
**Durum:** ⏳ Faz 2.

### #K5 — GoPhish paneline tarayıcıdan erişilemiyor   [Faz 1]
**Belirti:** `https://<kali-ip>:3333` açılmıyor.
**Neden:** `admin_server.listen_url` 127.0.0.1'e bağlı.
**Çözüm:** `/etc/gophish/config.json` içinde `listen_url`'ü `0.0.0.0:3333` yap, GoPhish'i yeniden başlat.
**Durum:** ⏳ Faz 1.

### #K6 — Kibana Discover'da Windows logu düşmüyor   [Faz 1]
**Belirti:** `logs-*` boş / Windows olayları gelmiyor.
**Neden:** Elastic Agent enroll değil ya da servis kapalı.
**Çözüm:** Windows'ta `elastic-agent status` → healthy mi; Fleet > Agents'ta enrolled mı;
SIEM'de `systemctl status elasticsearch kibana`. Ajan yoksa Fleet'ten kurulum komutunu al
(bkz. `docs/01-lab-setup.md` → C bölümü).
**Durum:** ⏳ Faz 1.

---

## Yaşanan hatalar (kronolojik)

<!-- Gerçek hatalar buraya eklenecek. Henüz yok. -->

_(Şimdilik boş — VM'ler açıldıkça dolacak.)_
