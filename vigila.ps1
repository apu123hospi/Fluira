# Pasa la prueba del antivirus en otro proceso y va contando lo que dice: si se queda parada, se sabe dónde.
param([string] $Que = 'todo')
$fuera = "$env:TEMP\vivo.txt"; $mal = "$env:TEMP\vivo-mal.txt"
$p = Start-Process pwsh -ArgumentList '-NoProfile', '-File', "$PSScriptRoot\vivo.ps1", $Que -PassThru -WindowStyle Hidden -RedirectStandardOutput $fuera -RedirectStandardError $mal
$dicho = 0; $fin = (Get-Date).AddSeconds(420)
while ((Get-Date) -lt $fin) {
  Start-Sleep 3
  $lineas = @(Get-Content $fuera -ErrorAction SilentlyContinue)
  for (; $dicho -lt $lineas.Count; $dicho++) { "$((Get-Date).ToString('HH:mm:ss')) $($lineas[$dicho])" }
  if ($p.HasExited) { break }
}
if (-not $p.HasExited) { "PARADO aqui"; Get-Process | Where-Object { $_.Path -and $_.ProcessName -match 'pwsh|Fluira|MpCmdRun|WerFault|consent' } | ForEach-Object { "  $($_.ProcessName) $($_.Id) $($_.StartTime) $($_.MainWindowTitle)" } }
Get-Content $mal -ErrorAction SilentlyContinue | Select-Object -First 8
Get-Process Fluira, MpCmdRun -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
if (-not $p.HasExited) { Stop-Process -Id $p.Id -Force }
[Environment]::Exit(0)
