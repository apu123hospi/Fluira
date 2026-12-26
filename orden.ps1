param([string] $Parte)
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$aqui = $PSScriptRoot; $salida = "$aqui\salida"; New-Item -ItemType Directory -Force $salida | Out-Null
$env:SCREENSHOTS = $salida; $env:IDIOMA = 'Spanish'
Set-Location "$aqui\pruebas"
if ($Parte -like '*antes') { Copy-Item "$aqui\antes\*" "$aqui\pruebas" -Force }
$c = '-method Fluira.Tests.SwitcherScreenTests.'
$que = switch -wildcard ($Parte) { 'isla*' { "${c}The_island_comes_to_rest_without_a_jump" } 'nave*' { "${c}A_browser_arrives_where_it_stays" } default { "${c}A_window_arrives_where_it_stays" } }
"RESULTADO $Parte"
$p = Start-Process .\xunit.console.exe -ArgumentList "Fluira.Tests.dll -parallel none -nologo -xml $salida\r.xml $que" -PassThru -NoNewWindow -RedirectStandardOutput "$env:TEMP\dice.txt"
$null = $p.Handle; if (-not $p.WaitForExit(400000)) { 'PARADO'; Stop-Process -Id $p.Id -Force }
Get-Content "$env:TEMP\dice.txt" -Encoding UTF8 | Select-Object -Last 40
if (Test-Path "$salida\r.xml") { ([xml](Get-Content "$salida\r.xml" -Raw -Encoding UTF8)).SelectNodes('//output') | ForEach-Object { $_.InnerText } }
