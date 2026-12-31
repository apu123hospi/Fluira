# Pasa un programa por el Defender de un Windows limpio, con la nube y el envío de muestras encendidos, y falla si dice algo o si no se ha podido preguntar.
param([Parameter(Mandatory)] [string] $Exe)
$ErrorActionPreference = 'Continue'
$mp = "$env:ProgramFiles\Windows Defender\MpCmdRun.exe"
$fallos = @()
function Corre($nombre, $con, $segundos) {
    $p = Start-Process $mp -ArgumentList $con -PassThru -NoNewWindow -RedirectStandardOutput "$env:TEMP\mp.txt"; $null = $p.Handle
    $sale = if ($p.WaitForExit($segundos * 1000)) { $p.ExitCode } else { Stop-Process -Id $p.Id -Force; 'que no acaba' }
    Write-Host "$nombre sale con $sale"
    Get-Content "$env:TEMP\mp.txt" | Select-Object -Last 8 | ForEach-Object { Write-Host "  $_" }
    $sale
}
function Prueba($que, [scriptblock] $como) { try { & $como; "OK: $que" } catch { "FALLO: $que. $_"; $script:fallos += $que } }

# Las máquinas de GitHub vienen con el Defender medio apagado y los discos sin mirar.
Prueba 'las exclusiones, fuera' { (Get-MpPreference).ExclusionPath | Where-Object { $_ } | ForEach-Object { Remove-MpPreference -ExclusionPath $_ -ErrorAction Stop } }
Prueba 'la nube y las muestras' { Set-MpPreference -MAPSReporting Advanced -SubmitSamplesConsent SendAllSamples -CloudBlockLevel High -CloudExtendedTimeout 50 -ErrorAction Stop }
Prueba 'la primera vista y las descargas' { Set-MpPreference -DisableBlockAtFirstSeen $false -DisableIOAVProtection $false -DisableBehaviorMonitoring $false -ErrorAction Stop }
Prueba 'en directo' { Set-MpPreference -DisableRealtimeMonitoring $false -ErrorAction Stop }
$null = Corre 'poner las definiciones al día' '-SignatureUpdate -MMPC' 150
Start-Sleep 10
$estado = Get-MpComputerStatus
$estado | Format-List AMRunningMode, RealTimeProtectionEnabled, IoavProtectionEnabled, BehaviorMonitorEnabled, AntivirusSignatureVersion | Out-String
if (-not $estado.RealTimeProtectionEnabled) { $fallos += 'la protección en directo no está encendida: no vale' }
if ((Corre 'preguntar a la nube' '-ValidateMapsConnection' 60) -ne 0) { $fallos += 'no llega a la nube: no vale' }

# Como quien la baja: en Descargas, y con la marca de que viene de internet.
$sitio = "$env:USERPROFILE\Downloads\Fluira"; New-Item -ItemType Directory -Force $sitio | Out-Null
$suyo = "$sitio\Fluira.exe"; $huella = (Get-FileHash $Exe).Hash
Copy-Item $Exe $suyo
Set-Content $suyo -Stream Zone.Identifier -Value "[ZoneTransfer]`r`nZoneId=3"
"Huella: $($huella.ToLowerInvariant())"
Start-Sleep 15
if ((Corre 'mirar el archivo' "-Scan -ScanType 3 -File `"$suyo`" -DisableRemediation" 120) -ne 0) { $fallos += 'lo ha dado por malo al mirarlo' }
Unblock-File $suyo # Si no, la primera vez pregunta SmartScreen, y aquí no hay quien conteste.
Prueba 'se deja abrir' { $p = Start-Process $suyo '--comprobar' -PassThru -ErrorAction Stop; $null = $p.Handle; if (-not $p.WaitForExit(90000)) { Stop-Process -Id $p.Id -Force; throw 'No acaba.' }; "--comprobar sale con $($p.ExitCode)" }
Prueba 'sigue abierta un minuto' { $p = Start-Process $suyo -PassThru -ErrorAction Stop; Start-Sleep 60; if ($p.HasExited) { throw "Se ha cerrado con $($p.ExitCode)." } }
Get-Process Fluira* -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Sleep 20
if (-not (Test-Path $suyo) -or (Get-FileHash $suyo).Hash -ne $huella) { $fallos += 'el archivo ya no está, o no es el mismo' }
$malo = @(Get-MpThreatDetection -ErrorAction SilentlyContinue)
if ($malo) { $fallos += 'ha detectado algo'; Get-MpThreat | Format-List ThreatName, SeverityID, Resources | Out-String }
Get-WinEvent -FilterHashtable @{ LogName = 'Microsoft-Windows-Windows Defender/Operational'; Id = 1006, 1007, 1015, 1116, 1117 } -ErrorAction SilentlyContinue | Select-Object -First 4 | ForEach-Object { $_.Message }
if ($fallos) { throw ($fallos -join '; ') }
'El Defender no dice nada.'
