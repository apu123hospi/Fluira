param([string] $Parte)
$ErrorActionPreference = 'Continue'
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$aqui = $PSScriptRoot; $salida = "$aqui\salida"; New-Item -ItemType Directory -Force $salida | Out-Null
$sonda = "$aqui\Fluira.Tests.exe"
choco install vigembus -y --no-progress 2>&1 | Select-Object -Last 6
Get-PnpDevice -FriendlyName '*Virtual Gamepad*' -ErrorAction SilentlyContinue | Format-Table FriendlyName, Status | Out-Host
if ($Parte -eq 'obs') { choco install obs-studio -y --no-progress 2>&1 | Select-Object -Last 4 }
& $sonda pantalla 1600 900
& $sonda esconde
& $sonda $Parte $salida
Get-WinEvent -FilterHashtable @{ LogName = 'Application'; StartTime = (Get-Date).AddMinutes(-10); Level = 1, 2 } -ErrorAction SilentlyContinue | Where-Object { $_.Message -match 'Fluira' } | Select-Object -First 4 | ForEach-Object { $_.Message }
exit 0
