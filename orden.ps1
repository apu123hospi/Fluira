param([string] $Parte)
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$aqui = $PSScriptRoot; $salida = "$aqui\salida"; New-Item -ItemType Directory -Force $salida | Out-Null
$env:SCREENSHOTS = $salida; $env:IDIOMA = 'Spanish'
Set-Location "$aqui\pruebas"
if ($Parte -like 'es*') { Set-Culture es-ES } else { $env:IDIOMA = 'English' }
$k = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'
Set-ItemProperty $k AppsUseLightTheme 0 -Type DWord; Set-ItemProperty $k SystemUsesLightTheme 0 -Type DWord
$m = '-method Fluira.Tests.ScreenshotTests.'
$que = if ($Parte -like '*1') { "${m}The_page_of_the_glass_bar_renders ${m}Snow_page_renders" } else { "${m}Pet_page_renders ${m}Shell_page_renders" }
"RESULTADO $Parte"
$p = Start-Process .\xunit.console.exe -ArgumentList "Fluira.Tests.dll -parallel none -nologo -xml $salida\r.xml $que" -PassThru -NoNewWindow -RedirectStandardOutput "$env:TEMP\dice.txt"
$null = $p.Handle; if (-not $p.WaitForExit(400000)) { 'PARADO'; Stop-Process -Id $p.Id -Force }
Get-Content "$env:TEMP\dice.txt" -Encoding UTF8 | Select-Object -Last 40
if (Test-Path "$salida\r.xml") { ([xml](Get-Content "$salida\r.xml" -Raw -Encoding UTF8)).SelectNodes('//output') | ForEach-Object { $_.InnerText } }
