# Pasa el antivirus de Windows, puesto como en un equipo normal, a la versión anterior y a la publicada, y actualiza de una a otra.
$ErrorActionPreference = 'Continue'
$mp = "$env:ProgramFiles\Windows Defender\MpCmdRun.exe"
$p = Get-MpPreference
"exclusiones de este equipo: $($p.ExclusionPath -join ' ')"
foreach ($x in $p.ExclusionPath) { Remove-MpPreference -ExclusionPath $x }
Set-MpPreference -DisableRealtimeMonitoring $false -DisableBehaviorMonitoring $false -DisableIOAVProtection $false -DisableScriptScanning $false -MAPSReporting Advanced -SubmitSamplesConsent NeverSend -PUAProtection Enabled -DisableBlockAtFirstSeen $false
Start-Sleep 10
foreach ($i in 1..4) { try { Update-MpSignature -ErrorAction Stop; "definiciones al día"; break } catch { "definiciones: $_"; Start-Sleep 15 } }
$e = Get-MpComputerStatus
"antivirus $($e.AntivirusEnabled), en directo $($e.RealTimeProtectionEnabled), comportamiento $($e.BehaviorMonitorEnabled), definiciones $($e.AntivirusSignatureVersion) de $($e.AntivirusSignatureLastUpdated)"
& $mp -ValidateMapsConnection
$sitio = "$env:USERPROFILE\Downloads\Fluira"; New-Item -ItemType Directory -Force $sitio | Out-Null
$raw = 'https://raw.githubusercontent.com/apu123hospi/Fluira/main'
Invoke-WebRequest "$raw/versiones/Fluira-3.14.2.exe" -OutFile "$sitio\publicada.exe"
Invoke-WebRequest "$raw/Fluira.zip" -OutFile "$sitio\Fluira.zip"
Copy-Item vieja\Fluira.exe "$sitio\anterior.exe"
Start-Sleep 5
foreach ($f in 'anterior.exe', 'publicada.exe', 'Fluira.zip') {
  "== $f existe $(Test-Path "$sitio\$f") $((Get-FileHash "$sitio\$f" -ErrorAction SilentlyContinue).Hash)"
  & $mp -Scan -ScanType 3 -File "$sitio\$f" -DisableRemediation; "RESULTADO $f sale con $LASTEXITCODE (0 limpio, 2 amenaza)"
}
"== actualizar con el antivirus en marcha"
try { ./arranque.ps1 vieja/Fluira.exe -Nueva nueva/Fluira.exe } catch { "FALLO $_" }
Start-Sleep 20
"== lo que ha detectado"
Get-MpThreatDetection | Format-List ThreatID, ProcessName, Resources, InitialDetectionTime, ActionSuccess
Get-MpThreat | Format-List ThreatName, SeverityID, Resources
Get-WinEvent -FilterHashtable @{ LogName = 'Microsoft-Windows-Windows Defender/Operational'; Id = 1006,1007,1015,1116,1117,1121,1123,1127 } -ErrorAction SilentlyContinue | Select-Object -First 10 | Format-List TimeCreated, Id, Message
"FIN"; exit 0
