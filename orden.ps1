param([string] $Parte)
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$aqui = $PSScriptRoot; $salida = "$aqui\salida"; New-Item -ItemType Directory -Force $salida | Out-Null
$env:SCREENSHOTS = $salida; $env:IDIOMA = 'Spanish'
Set-Location "$aqui\pruebas"
$g = 'Fluira.Tests.ScreenshotTests.Every_part_of_a_page_renders'
$que = switch ($Parte) {
  'pantalla' { '-class Fluira.Tests.DisplayTests -method Fluira.Tests.HardwareTests.Launching_a_game_changes_the_screen_and_closing_it_restores_it -method Fluira.Tests.HardwareTests.Leaving_the_game_gives_the_screen_back_only_if_chosen' }
  'max' { '-class Fluira.Tests.MaxTests -class Fluira.Tests.IslandTests -class Fluira.Tests.GameSessionTests -class Fluira.Tests.LauncherTests -class Fluira.Tests.PetTests -method Fluira.Tests.ScreenshotTests.Max_page_renders -method Fluira.Tests.ScreenshotTests.The_welcome_to_max_plays_once -method Fluira.Tests.ScreenshotTests.Pages_open_quietly_without_max -method Fluira.Tests.ScreenshotTests.The_sheet_of_a_game_renders' }
  'todas' { '-method Fluira.Tests.ScreenshotTests.Every_screen_renders' }
  'ventana' { '-class Fluira.Tests.FootprintTests -class Fluira.Tests.SketchTests' }
  'a' { "-method $g" } 'b' { "-method ${g}_in_the_second_group" } 'c' { "-method ${g}_in_the_third_group" } 'd' { "-method ${g}_in_the_fourth_group" }
}
"RESULTADO $Parte"
$p = Start-Process .\xunit.console.exe -ArgumentList "Fluira.Tests.dll -parallel none -nologo -xml $salida\r.xml $que" -PassThru -NoNewWindow -RedirectStandardOutput "$env:TEMP\dice.txt"
$null = $p.Handle; if (-not $p.WaitForExit(400000)) { 'PARADO'; Stop-Process -Id $p.Id -Force }
Get-Content "$env:TEMP\dice.txt" -Encoding UTF8 | Select-Object -Last 40
if (Test-Path "$salida\r.xml") { ([xml](Get-Content "$salida\r.xml" -Raw -Encoding UTF8)).SelectNodes('//output') | ForEach-Object { $_.InnerText } }
