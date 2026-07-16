$out = "C:\Users\test\wincheck.txt"
$L = @()
$L += "== whoami =="
$L += (whoami)
$L += (whoami /groups | Select-String "Administrators|High Mandatory|Medium Mandatory" | Out-String).Trim()
$L += "== IPv4 (192.168.*) =="
$L += (Get-NetIPAddress -AddressFamily IPv4 | Where-Object {$_.IPAddress -like "192.168.*"} | Select-Object IPAddress,InterfaceAlias | Out-String).Trim()
$L += "== Office / Excel =="
$xl = @(
  "C:\Program Files\Microsoft Office\root\Office16\EXCEL.EXE",
  "C:\Program Files (x86)\Microsoft Office\root\Office16\EXCEL.EXE",
  "C:\Program Files\Microsoft Office\Office16\EXCEL.EXE",
  "C:\Program Files (x86)\Microsoft Office\Office16\EXCEL.EXE",
  "C:\Program Files (x86)\Microsoft Office\Office15\EXCEL.EXE"
) | Where-Object { Test-Path $_ }
if ($xl) { $L += "EXCEL found: $($xl -join ', ')" } else { $L += "EXCEL: NOT FOUND in common paths" }
$L += "== Elastic Agent =="
if (Test-Path "C:\Program Files\Elastic\Agent\elastic-agent.exe") { $L += "agent exe: PRESENT" } else { $L += "agent exe: MISSING" }
$L += (Get-Service -Name "Elastic Agent" -ErrorAction SilentlyContinue | Select-Object Name,Status | Out-String).Trim()
$L += "== Sysmon =="
$sm = Get-Service -Name "Sysmon*" -ErrorAction SilentlyContinue | Select-Object Name,Status | Out-String
if ($sm.Trim()) { $L += $sm.Trim() } else { $L += "Sysmon: no service found" }
$L += "== Defender realtime =="
try { $L += (Get-MpComputerStatus | Select-Object RealTimeProtectionEnabled,IsTamperProtected | Out-String).Trim() } catch { $L += "Get-MpComputerStatus needs elevation" }
$L += "DONE"
$L | Out-File $out -Encoding utf8
