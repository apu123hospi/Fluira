param([string] $Parte)
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$aqui = $PSScriptRoot; $salida = "$aqui\salida"; New-Item -ItemType Directory -Force $salida | Out-Null
$env:IDIOMA = 'Spanish'; $env:SCREENSHOTS = $salida
Set-Location "$aqui\pruebas"
$p = Start-Process .\xunit.console.exe -ArgumentList "Fluira.Tests.dll -parallel none -nologo -method Fluira.Tests.SpeedTests.Lyrics_on_the_screen_move_with_the_monitor" -PassThru -NoNewWindow -RedirectStandardOutput "$env:TEMP\dice.txt"
$null = $p.Handle; if (-not $p.WaitForExit(200000)) { 'PARADO'; Stop-Process -Id $p.Id -Force }
Get-Content "$env:TEMP\dice.txt" -Encoding UTF8 | Select-Object -Last 14
Get-Content "$salida\medidas.txt" -Encoding UTF8 -ErrorAction Ignore | ForEach-Object { "MEDIDA $_" }
