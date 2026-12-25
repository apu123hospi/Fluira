param([string] $Parte)
$ErrorActionPreference = 'Continue'
$ProgressPreference = 'SilentlyContinue'
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$aqui = $PSScriptRoot; $salida = "$aqui\salida"; New-Item -ItemType Directory -Force $salida | Out-Null
$sonda = "$aqui\Fluira.Tests.exe"
# El instalador nuevo no admite Windows Server 2022; el de antes, sí.
if ($Parte -eq 'otros-entero') {
$cual = if ((Get-CimInstance Win32_OperatingSystem).BuildNumber -lt 26000) { @('--version', '1.17.333') } else { @() }
choco install vigembus -y --no-progress @cual 2>&1 | Select-Object -Last 4
Get-PnpDevice -FriendlyName '*Virtual*Gamepad*' -ErrorAction SilentlyContinue | Format-Table FriendlyName, Status | Out-Host
}
& $sonda pantalla 1600 900
& $sonda esconde
if ($Parte -match '^(.*)-(\d+)$') { $Parte = $Matches[1]; & $sonda escala $Matches[2]; Start-Sleep 3 }
& $sonda $Parte $salida
exit 0
