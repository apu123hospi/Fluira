# Como en un ordenador de casa y con las funciones encendidas: que el antivirus tenga tiempo de verlo trabajar.
param([string] $Que = 'todo', [int] $Paso = 0)
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$ErrorActionPreference = 'Continue'
$mp = "$env:ProgramFiles\Windows Defender\MpCmdRun.exe"
function Prueba($que, [scriptblock] $como) { try { & $como; "OK $que" } catch { "NO $que : $_" } }
$data = "$env:LOCALAPPDATA\Fluira"
$sitio = "$env:USERPROFILE\Downloads\Fluira"; New-Item -ItemType Directory -Force $sitio | Out-Null
$a = "$sitio\Fluira.exe"

if ($Paso -in 0, 1) {
& $mp -SignatureUpdate -MMPC | Select-Object -Last 1
Prueba 'nube' { Set-MpPreference -MAPSReporting Advanced -SubmitSamplesConsent SendAllSamples -CloudBlockLevel Default -CloudExtendedTimeout 50 -ErrorAction Stop }
Prueba 'primera vista' { Set-MpPreference -DisableBlockAtFirstSeen $false -DisableIOAVProtection $false -PUAProtection Enabled -ErrorAction Stop }
Prueba 'en directo' { Set-MpPreference -DisableRealtimeMonitoring $false -ErrorAction Stop }
Prueba 'comportamiento' { Set-MpPreference -DisableBehaviorMonitoring $false -ErrorAction Stop }
Prueba 'archivos' { Set-MpPreference -DisableArchiveScanning $false -DisableScriptScanning $false -ErrorAction Stop }
foreach ($x in @((Get-MpPreference).ExclusionPath)) { if ($x) { Prueba "sin excluir $x" { Remove-MpPreference -ExclusionPath $x -ErrorAction Stop } } }
Start-Sleep 8
$e = Get-MpComputerStatus; $q = Get-MpPreference
"en directo $($e.RealTimeProtectionEnabled), comportamiento $($e.BehaviorMonitorEnabled), nube $($q.MAPSReporting), definiciones $($e.AntivirusSignatureVersion) de $($e.AntivirusSignatureLastUpdated)"
}
if ($Paso -in 0, 2) {
Set-Content "$env:TEMP\desde.txt" 'si'
$data = "$env:LOCALAPPDATA\Fluira"; New-Item -ItemType Directory -Force $data | Out-Null
$si = '{"Enabled":true}'
$cosas = @{
  nada = @{ }
  barra = @{ 'barra.json' = '{"Enabled":true,"HidesWindows":true}'; 'alt-tab.json' = $si }
  adornos = @{ 'nieve.json' = $si; 'rastro.json' = $si; 'mascotas.json' = $si; 'isla.json' = $si; 'reloj.json' = $si; 'overlay.json' = $si; 'crosshair.json' = '{"Enabled":true,"OnlyInGames":false}' }
  windows = @{ 'windows.json' = '{"IsOn":true,"Parts":[0,1,2,3]}' }
  musica = @{ 'musica.json' = $si; 'letra.json' = '{"Enabled":true,"Finds":true}'; 'letra-fondo.json' = '{"Enabled":true,"HasStarted":true}'; 'fondo.json' = $si; 'volumen.json' = $si }
}
foreach ($grupo in $cosas.Keys) { if ($Que -eq 'todo' -or $Que -eq $grupo) { foreach ($f in $cosas[$grupo].Keys) { [IO.File]::WriteAllText("$data\$f", $cosas[$grupo][$f]) } } }
Copy-Item "$PSScriptRoot\variantes\r-4.3.0.exe" $a
Set-Content -Path $a -Stream Zone.Identifier -Value "[ZoneTransfer]`r`nZoneId=3" -ErrorAction SilentlyContinue
Start-Sleep 5
}
if ($Paso -in 0, 3) {
for ($vez = 1; $vez -le 2; $vez++) {
  if (-not (Test-Path $a)) { "vez $vez : YA NO ESTA"; break }
  try {
    $como = New-Object Diagnostics.ProcessStartInfo $a; $como.UseShellExecute = $false
    $p = [Diagnostics.Process]::Start($como)
    $fuera = $p.WaitForExit(75000)
    $hay = (Get-Process Fluira -ErrorAction SilentlyContinue | Measure-Object).Count
    "vez $vez : $(if ($fuera) { "SE HA CERRADO con $($p.ExitCode)" } else { 'sigue abierto' }), procesos $hay, archivos en sus datos: $((Get-ChildItem $data -File | ForEach-Object Name) -join ' ')"
    if (-not $fuera) { $null = $p.CloseMainWindow(); Start-Sleep 2; Get-Process Fluira -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq $a } | Stop-Process -Force }
  } catch { "vez $vez : NO SE ABRE $($_.Exception.Message)" }
  Start-Sleep 5
}
}
if ($Paso -in 0, 4) {
$t = "$env:TEMP\m.txt"
foreach ($d in $a, $data) { $m = Start-Process $mp -ArgumentList "-Scan -ScanType 3 -File `"$d`" -DisableRemediation" -PassThru -NoNewWindow -RedirectStandardOutput $t; $null = $m.Handle; if ($m.WaitForExit(90000)) { "MIRA $d sale con $($m.ExitCode)"; Get-Content $t | Select-String 'Threat|found' | ForEach-Object { "   $_" } } else { "MIRA $d no acaba" } }
if (Test-Path "$data\error.log") { 'ERROR.LOG'; Get-Content "$data\error.log" | Select-Object -First 12 }
}
if ($Paso -in 0, 5) {
Start-Sleep 10
Get-MpThreatDetection -ErrorAction SilentlyContinue | ForEach-Object { $d = $_; "DETECTADO $((Get-MpThreat -ThreatID $d.ThreatID -ErrorAction SilentlyContinue).ThreatName) | $($d.ProcessName) | $($d.Resources -join ' ')" }
Get-WinEvent -FilterHashtable @{ LogName = 'Microsoft-Windows-Windows Defender/Operational'; Id = 1006, 1015, 1116, 1117, 1121, 1122, 1123, 1124, 1127; StartTime = (Get-Item "$env:TEMP\desde.txt").LastWriteTime } -ErrorAction SilentlyContinue | Select-Object -First 10 | ForEach-Object { "AVISO $($_.Id) $(($_.Message -replace '\s+', ' ').Substring(0, [Math]::Min(500, ($_.Message -replace '\s+', ' ').Length)))" }
Get-WinEvent -LogName 'Microsoft-Windows-Windows Defender/Operational' -MaxEvents 25 -ErrorAction SilentlyContinue | ForEach-Object { "SUCESO $($_.TimeCreated.ToString('HH:mm:ss')) $($_.Id): " + (($_.Message -split "`n")[0..2] -join ' ').Trim() }
Get-ChildItem "$env:LOCALAPPDATA\Fluira" -File -ErrorAction SilentlyContinue | ForEach-Object { "ARCHIVO $($_.Name) $($_.Length)" }
Get-NetTCPConnection -State Established -ErrorAction SilentlyContinue | Group-Object OwningProcess | ForEach-Object { "CONEXIONES $((Get-Process -Id $_.Name -ErrorAction SilentlyContinue).ProcessName) $($_.Count)" }
'== fin'

}
[Environment]::Exit(0)
