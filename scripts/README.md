# scripts/ — vmrun ile host'tan VM orkestrasyonu

Bu klasördeki scriptler, Claude'un Windows host'undan `vmrun` (VMware Workstation CLI) kullanarak
VM'leri **headless** sürmesi için kullanıldı. Faz 1'de gerçekten çalıştırıldılar. Rapordaki
"replikasyon" ve "otomasyon" anlatısı için buradalar.

## vmrun temel kalıbı
```
$vmrun = "C:\Program Files (x86)\VMware\VMware Workstation\vmrun.exe"
# VM aç:            & $vmrun -T ws start "D:\Virtual Machines\<vm>.vmx" gui
# Guest IP:         & $vmrun -T ws getGuestIPAddress "<vmx>"
# Snapshot:         & $vmrun -T ws snapshot "<vmx>" "temiz-baslangic"
# Dosya kopyala →:  & $vmrun -T ws -gu <user> -gp <pass> copyFileFromHostToGuest "<vmx>" host guest
# Komut çalıştır:   & $vmrun -T ws -gu <user> -gp <pass> runProgramInGuest "<vmx>" <prog> <args>
# Dosya kopyala ←:  & $vmrun -T ws -gu <user> -gp <pass> copyFileFromGuestToHost "<vmx>" guest host
```
**Kimlikler:** Kali `kali/kali`, Windows kurban `test/test` (local admin, High integrity).

**Altın kural (bkz. TROUBLESHOOTING #L4):** Karmaşık komutu inline geçme — script'i guest'e
kopyala, öyle çalıştır. Windows'ta `.ps1`'i bir `.bat` içinden `powershell -File` ile çağır ve
çıktıyı `C:\Users\test\...` altına al (Windows\Temp'e `test` yazamıyor).

## Dosyalar
| Script | Çalıştığı VM | Ne yapar |
|--------|--------------|----------|
| `kali-diag.sh` | Kali | id/ip/route/nmcli + ping .152/.153 + internet + msf/gophish var mı |
| `kali-set-ip.sh` | Kali | eth0'ı statik **192.168.4.155** yapar (nmcli), doğrular |
| `kali-gophish-install.sh` | Kali | kali-archive-keyring yeniler (#K2 fix) → apt update → `gophish` kurar |
| `kali-gophish-setup.sh` | Kali | `listen_url`→0.0.0.0:3333, servisi başlatır, admin şifresini journal'dan çeker |
| `win-check.ps1` | Kurban | whoami/ip/Office/Excel/Elastic Agent/Sysmon/Defender durumu |
| `win-run-ps.bat` | Kurban | `win-check.ps1`'i cmd'den çalıştıran sarmalayıcı (arg tuzağını çözer) |

## Çalıştırma örneği (kurban kontrolü)
```powershell
$vmrun="C:\Program Files (x86)\VMware\VMware Workstation\vmrun.exe"; $win="D:\Virtual Machines\Windows 10 x64 MCiber.vmx"
& $vmrun -T ws -gu test -gp test copyFileFromHostToGuest $win scripts\win-check.ps1 "C:\Users\test\win-check.ps1"
& $vmrun -T ws -gu test -gp test copyFileFromHostToGuest $win scripts\win-run-ps.bat "C:\Users\test\run.bat"
& $vmrun -T ws -gu test -gp test runProgramInGuest $win "C:\Windows\System32\cmd.exe" "/c" "C:\Users\test\run.bat"
& $vmrun -T ws -gu test -gp test copyFileFromGuestToHost $win "C:\Users\test\wincheck.txt" .\wincheck.txt
```
