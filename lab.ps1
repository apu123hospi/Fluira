param([string] $Parte)
if ($Parte -like "def-*") { & "$PSScriptRoot\vigila.ps1" ($Parte -replace "^def-", ""); exit 0 }
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$aqui = $PSScriptRoot; $salida = "$aqui\salida"; New-Item -ItemType Directory -Force $salida | Out-Null
$s = "$aqui\sonda\Fluira.Tests.exe"; & "$aqui\efectos.ps1" | Out-Null; & $s pantalla 1600 900; & $s esconde; & $s oscuro 1; Start-Sleep 2
& $s lab ($Parte -replace '^lab-', '') $salida
