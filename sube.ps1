# La actualizacion tal como la hace el programa en casa: la version anterior baja la nueva y se cambia por ella, con el antivirus entero.
param([string] $Nivel = 'Default', [string] $Vieja = 'v3.14.1.exe')
$ErrorActionPreference = 'Continue'
$mp = "$env:ProgramFiles\Windows Defender\MpCmdRun.exe"
function Prueba($que, [scriptblock] $como) { try { & $como; "OK $que" } catch { "NO $que : $_" } }
& $mp -SignatureUpdate -MMPC | Select-Object -Last 1
Prueba 'nube' { Set-MpPreference -MAPSReporting Advanced -SubmitSamplesConsent SendAllSamples -CloudBlockLevel $Nivel -CloudExtendedTimeout 50 -ErrorAction Stop }
Prueba 'primera vista' { Set-MpPreference -DisableBlockAtFirstSeen $false -DisableIOAVProtection $false -PUAProtection Enabled -ErrorAction Stop }
Prueba 'en directo' { Set-MpPreference -DisableRealtimeMonitoring $false -ErrorAction Stop }
Prueba 'comportamiento' { Set-MpPreference -DisableBehaviorMonitoring $false -ErrorAction Stop }
foreach ($x in @((Get-MpPreference).ExclusionPath)) { if ($x) { Prueba "sin excluir $x" { Remove-MpPreference -ExclusionPath $x -ErrorAction Stop } } }
Start-Sleep 10
$e = Get-MpComputerStatus
$q = Get-MpPreference
"nivel $($q.CloudBlockLevel), nube $($q.MAPSReporting), muestras $($q.SubmitSamplesConsent), en directo $($e.RealTimeProtectionEnabled), comportamiento $($e.BehaviorMonitorEnabled), definiciones $($e.AntivirusSignatureVersion), $((Get-CimInstance Win32_OperatingSystem).Caption)"
$sitio = "$env:USERPROFILE\Downloads\Fluira-main (1)\Fluira-main\Fluira"
New-Item -ItemType Directory -Force $sitio | Out-Null
$a = "$sitio\Fluira.exe"
Copy-Item "$PSScriptRoot\variantes\$Vieja" $a
Set-Content -Path $a -Stream Zone.Identifier -Value "[ZoneTransfer]`r`nZoneId=3" -ErrorAction SilentlyContinue
"antes: $((Get-Item $a).VersionInfo.FileVersion)"
$como = New-Object Diagnostics.ProcessStartInfo $a, '--actualizar'
$como.UseShellExecute = $false
$p = [Diagnostics.Process]::Start($como)
$mios = @($p.Id)
for ($i = 0; $i -lt 18; $i++) {
  Start-Sleep 5
  $hay = (Get-ChildItem $sitio | ForEach-Object { "$($_.Name) $($_.Length)" }) -join ', '
  $en = @(Get-Process Fluira* -ErrorAction SilentlyContinue)
  foreach ($x in $en) { if ($mios -notcontains $x.Id) { $mios += $x.Id } }
  $v = if (Test-Path $a) { (Get-Item $a).VersionInfo.FileVersion } else { 'NO ESTA' }
  "PASO $($i * 5 + 5) s | Fluira.exe $v | en marcha $($en.Count) | $hay"
  if ($v -like '3.14.2*' -and $i -ge 8) { break }
}
"RESULTADO $Nivel | de $Vieja a $(if (Test-Path $a) { (Get-Item $a).VersionInfo.FileVersion } else { 'NO ESTA' }) | en marcha $(@(Get-Process Fluira* -ErrorAction SilentlyContinue).Count)"
Start-Sleep 5
Get-MpThreatDetection -ErrorAction SilentlyContinue | ForEach-Object { $d = $_; "DETECTADO $((Get-MpThreat -ThreatID $d.ThreatID -ErrorAction SilentlyContinue).ThreatName) | $($d.Resources -join ' ') | $($d.ProcessName)" }
Get-WinEvent -FilterHashtable @{ LogName = 'Microsoft-Windows-Windows Defender/Operational'; Id = 1006, 1015, 1116, 1117, 1121 } -ErrorAction SilentlyContinue | Select-Object -First 6 | ForEach-Object { "AVISO $($_.Id): " + (($_.Message -split "`n" | Where-Object { $_ -match 'Name:|Path:|Detection Source|Process Name' }) -join ' ; ') }
$registro = "$env:LOCALAPPDATA\Fluira\error.log"
if (Test-Path $registro) { 'error.log:'; Get-Content $registro | Select-Object -Last 15 }
foreach ($id in $mios) { Stop-Process -Id $id -Force -ErrorAction SilentlyContinue }
'== fin'
exit 0
