# Como en un ordenador de casa: la nube del antivirus recibe la muestra, y el programa se abre de verdad.
param([string] $Nivel = 'Default', [string] $Cuales = '*')
$ErrorActionPreference = 'Continue'
$mp = "$env:ProgramFiles\Windows Defender\MpCmdRun.exe"
function Prueba($que, [scriptblock] $como) { try { & $como; "OK $que" } catch { "NO $que : $_" } }
& $mp -SignatureUpdate -MMPC | Select-Object -Last 1
Prueba 'nube' { Set-MpPreference -MAPSReporting Advanced -SubmitSamplesConsent SendAllSamples -CloudBlockLevel $Nivel -CloudExtendedTimeout 50 -ErrorAction Stop }
Prueba 'primera vista' { Set-MpPreference -DisableBlockAtFirstSeen $false -DisableIOAVProtection $false -PUAProtection Enabled -ErrorAction Stop }
Prueba 'en directo' { Set-MpPreference -DisableRealtimeMonitoring $false -ErrorAction Stop }
Prueba 'comportamiento' { Set-MpPreference -DisableBehaviorMonitoring $false -ErrorAction Stop }
Prueba 'archivos' { Set-MpPreference -DisableArchiveScanning $false -DisableScriptScanning $false -ErrorAction Stop }
foreach ($x in @((Get-MpPreference).ExclusionPath)) { if ($x) { Prueba "sin excluir $x" { Remove-MpPreference -ExclusionPath $x -ErrorAction Stop } } }
Start-Sleep 10
$e = Get-MpComputerStatus
$q = Get-MpPreference
"nivel $($q.CloudBlockLevel), nube $($q.MAPSReporting), muestras $($q.SubmitSamplesConsent), en directo $($e.RealTimeProtectionEnabled), comportamiento $($e.BehaviorMonitorEnabled), definiciones $($e.AntivirusSignatureVersion), exclusiones $($q.ExclusionPath -join ' '), $((Get-CimInstance Win32_OperatingSystem).Caption)"
$sitio = "$env:USERPROFILE\Downloads\Fluira-main (1)\Fluira-main\Fluira"
New-Item -ItemType Directory -Force $sitio | Out-Null
foreach ($f in Get-ChildItem "$PSScriptRoot\variantes" -Filter $Cuales | Sort-Object Name) {
  $a = "$sitio\$($f.Name)"
  $abre = ''
  Copy-Item $f.FullName $a
  Set-Content -Path $a -Stream Zone.Identifier -Value "[ZoneTransfer]`r`nZoneId=3" -ErrorAction SilentlyContinue # Como bajada de internet.
  Start-Sleep 6
  $dice = 'ya no esta'
  $nombre = ''
  if (Test-Path $a) {
    $m = Start-Process $mp -ArgumentList "-Scan -ScanType 3 -File `"$a`" -DisableRemediation" -PassThru -NoNewWindow -RedirectStandardOutput "$env:TEMP\mira.txt"
    $null = $m.Handle
    if ($m.WaitForExit(60000)) { $dice = $m.ExitCode } else { $dice = 'NO ACABA'; Stop-Process -Id $m.Id -Force }
    $nombre = (Get-Content "$env:TEMP\mira.txt" | Select-String 'Threat  ') -join ' '
  }
  if ($f.Extension -eq '.exe' -and (Test-Path $a)) {
    try {
      $como = New-Object Diagnostics.ProcessStartInfo $a
      $como.UseShellExecute = $false # Asi Windows no pregunta antes de abrirlo, y sigue marcado como bajado de internet.
      $p = [Diagnostics.Process]::Start($como)
      if ($p.WaitForExit(12000)) { $abre = "se abre y sale con $($p.ExitCode)" } else { $abre = 'se abre y sigue'; Stop-Process -Id $p.Id -Force }
    } catch { $abre = "NO SE ABRE: $($_.Exception.Message)" }
    Start-Sleep 3
  }
  "MIRA $Nivel | $($f.Name) | $dice $nombre | $abre | sigue $(Test-Path $a)"
}
Start-Sleep 8
Get-MpThreatDetection -ErrorAction SilentlyContinue | ForEach-Object { $d = $_; "DETECTADO $((Get-MpThreat -ThreatID $d.ThreatID -ErrorAction SilentlyContinue).ThreatName) | $($d.Resources -join ' ') | $($d.ProcessName)" }
Get-WinEvent -FilterHashtable @{ LogName = 'Microsoft-Windows-Windows Defender/Operational'; Id = 1006, 1015, 1116, 1117, 1121 } -ErrorAction SilentlyContinue | Select-Object -First 6 | ForEach-Object { "AVISO $($_.Id): " + (($_.Message -split "`n" | Where-Object { $_ -match 'Name:|Path:|Nombre|Ruta|Detection Source|Process Name' }) -join ' ; ') }
'== fin'
exit 0
