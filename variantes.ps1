# Que variante le da mala espina al antivirus de Windows, con la nube cada vez mas desconfiada.
param([string] $Nivel = 'Default')
$ErrorActionPreference = 'Continue'
$mp = "$env:ProgramFiles\Windows Defender\MpCmdRun.exe"
function Prueba($que, [scriptblock] $como) { try { & $como; "OK $que" } catch { "NO $que : $_" } }
& $mp -SignatureUpdate -MMPC | Select-Object -Last 1
Prueba 'nube' { Set-MpPreference -MAPSReporting Advanced -SubmitSamplesConsent NeverSend -CloudBlockLevel $Nivel -CloudExtendedTimeout 20 -ErrorAction Stop }
Prueba 'primera vista' { Set-MpPreference -DisableBlockAtFirstSeen $false -DisableIOAVProtection $false -PUAProtection Enabled -ErrorAction Stop }
Prueba 'en directo' { Set-MpPreference -DisableRealtimeMonitoring $false -ErrorAction Stop }
Prueba 'que mire tambien en C' { Remove-MpPreference -ExclusionPath 'C:\' -ErrorAction Stop }
Start-Sleep 10
$e = Get-MpComputerStatus
$q = Get-MpPreference
"nivel $($q.CloudBlockLevel), nube $($q.MAPSReporting), en directo $($e.RealTimeProtectionEnabled), comportamiento $($e.BehaviorMonitorEnabled), definiciones $($e.AntivirusSignatureVersion), exclusiones $($q.ExclusionPath -join ' ')"
$sitio = "$env:USERPROFILE\Downloads\Mirar"
New-Item -ItemType Directory -Force $sitio | Out-Null
foreach ($f in Get-ChildItem "$PSScriptRoot\variantes" | Sort-Object Name) {
  $a = "$sitio\$($f.Name)"
  $abre = ''
  Copy-Item $f.FullName $a
  Set-Content -Path $a -Stream Zone.Identifier -Value "[ZoneTransfer]`r`nZoneId=3" -ErrorAction SilentlyContinue # Como bajada de internet.
  Start-Sleep 2
  $m = Start-Process $mp -ArgumentList "-Scan -ScanType 3 -File $a -DisableRemediation" -PassThru -NoNewWindow -RedirectStandardOutput "$env:TEMP\mira.txt"
  $null = $m.Handle
  if ($m.WaitForExit(40000)) { $dice = $m.ExitCode } else { $dice = 'NO ACABA'; Stop-Process -Id $m.Id -Force }
  $nombre = (Get-Content "$env:TEMP\mira.txt" | Select-String 'Threat  ') -join ' '
  Unblock-File $a -ErrorAction SilentlyContinue # Si no, Windows pregunta antes de abrirlo, y aqui no contesta nadie.
  if ($f.Extension -eq '.exe' -and (Test-Path $a)) {
    try {
      $p = Start-Process $a -ArgumentList '--comprobar' -PassThru -ErrorAction Stop
      $null = $p.Handle
      if ($p.WaitForExit(12000)) { $abre = "abre y sale con $($p.ExitCode)" } else { Stop-Process -Id $p.Id -Force; $abre = 'abre' }
    } catch { $abre = "NO ABRE: $($_.Exception.Message)" }
  }
  "MIRA $Nivel | $($f.Name) | $dice $nombre | $abre | sigue $(Test-Path $a)"
}
Start-Sleep 5
Get-MpThreatDetection -ErrorAction SilentlyContinue | ForEach-Object { $d = $_; "DETECTADO $((Get-MpThreat -ThreatID $d.ThreatID -ErrorAction SilentlyContinue).ThreatName) $($d.Resources -join ' ')" }
'== fin'
exit 0
