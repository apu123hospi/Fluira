# Baja la versión publicada como lo hace el actualizador, con la protección en directo y la de la nube encendidas, y mira si el antivirus dice algo.
$ErrorActionPreference = 'Continue'
$mp = "$env:ProgramFiles\Windows Defender\MpCmdRun.exe"
function Corre($nombre, $con, $segundos) {
  $p = Start-Process $mp -ArgumentList $con -PassThru -NoNewWindow -RedirectStandardOutput "$env:TEMP\mp.txt"; $null = $p.Handle
  if ($p.WaitForExit($segundos * 1000)) { "RESULTADO $nombre sale con $($p.ExitCode)" } else { "RESULTADO $nombre NO ACABA"; Stop-Process -Id $p.Id -Force }
  Get-Content "$env:TEMP\mp.txt" | Select-Object -Last 12 | ForEach-Object { "  $_" }
}
function Prueba($que, [scriptblock] $como) { try { & $como; "OK $que" } catch { "NO $que : $_" } }
Corre 'definiciones' '-SignatureUpdate -MMPC' 120
Prueba 'nube' { Set-MpPreference -MAPSReporting Advanced -SubmitSamplesConsent NeverSend -ErrorAction Stop }
Prueba 'primera vista' { Set-MpPreference -DisableBlockAtFirstSeen $false -DisableIOAVProtection $false -ErrorAction Stop }
Prueba 'en directo' { Set-MpPreference -DisableRealtimeMonitoring $false -ErrorAction Stop }
Prueba 'sin C exclusión' { Remove-MpPreference -ExclusionPath 'C:\' -ErrorAction Stop }
Start-Sleep 10
Get-MpComputerStatus | Format-List AMRunningMode, RealTimeProtectionEnabled, IoavProtectionEnabled, BehaviorMonitorEnabled, AntivirusSignatureVersion
$pre = Get-MpPreference; "nube $($pre.MAPSReporting), exclusiones $($pre.ExclusionPath -join ' ')"
Corre 'conexión con la nube' '-ValidateMapsConnection' 40
$sitio = "$env:USERPROFILE\Downloads\Fluira"; New-Item -ItemType Directory -Force $sitio | Out-Null
$raw = 'https://raw.githubusercontent.com/apu123hospi/Fluira/main'
(New-Object Net.WebClient).DownloadFile("$raw/versiones/Fluira-3.14.2.exe", "$sitio\Fluira.nueva.exe")
Copy-Item vieja\Fluira.exe "$sitio\Fluira.anterior.exe"
foreach ($f in 'Fluira.nueva.exe', 'Fluira.anterior.exe') {
  Start-Sleep 5
  if (Test-Path "$sitio\$f") { Prueba "abrir $f" { $p = Start-Process "$sitio\$f" -ArgumentList '--comprobar' -PassThru -ErrorAction Stop; $null = $p.Handle; if ($p.WaitForExit(50000)) { "$f --comprobar sale con $($p.ExitCode)" } else { "$f no acaba"; Stop-Process -Id $p.Id -Force } } } else { "FALTA $f" }
  Corre "mirar $f" "-Scan -ScanType 3 -File $sitio\$f -DisableRemediation" 60
  "sigue $f $(Test-Path "$sitio\$f")"
}
Start-Sleep 15
"== lo detectado"
Get-MpThreat -ErrorAction SilentlyContinue | Format-List ThreatName, SeverityID, Resources
Get-WinEvent -FilterHashtable @{ LogName = 'Microsoft-Windows-Windows Defender/Operational'; Id = 1006, 1007, 1015, 1116, 1117 } -ErrorAction SilentlyContinue | Select-Object -First 4 | ForEach-Object { $_.Message }
"== fin"; exit 0
