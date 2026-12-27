param([string] $Parte)
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$aqui = $PSScriptRoot; $salida = "$aqui\salida"; New-Item -ItemType Directory -Force $salida | Out-Null
$env:IDIOMA = 'Spanish'; $env:SCREENSHOTS = $salida
Set-Location "$aqui\pruebas"
$N = 'Fluira.Tests'
switch -Wildcard ($Parte) {
  'apagar'  { $a = "-method $N.DesktopTests.Turning_it_off_for_a_moment_leaves_windows_as_it_was -method $N.DesktopTests.The_volume_is_shown_by_windows_or_by_fluira_but_never_by_both" }
  'reposo1' { $env:TOCA = 'Pets,Desk,Clock,Lyrics'; $a = "-method $N.SpeedTests.A_page_opens" }
  'reposo2' { $env:TOCA = 'Lyrics,Discord,Toasts,Overlay,Crosshair,Performance,Memory,Screen,Sound,Network,Advice,Look,Footprint,Updates,Max'; $a = "-method $N.SpeedTests.A_page_opens" }
  'tirones' { $env:TIRONES = 'abrir'; $a = "-method $N.StallTests.Where_the_window_stutters" }
  'todo'    { $env:TIRONES = 'todo abrir'; $a = "-method $N.StallTests.Where_the_window_stutters" }
  'fotos'   { $a = "-method $N.ScreenshotTests.The_desktop_page_renders -method $N.ScreenshotTests.The_window_renders_in_the_dark -method $N.ScreenshotTests.The_window_renders_in_the_light" }
  'pruebas' { $a = "-class $N.HubTests -class $N.PowerTests -class $N.MaxTests -class $N.SketchTests -class $N.LookTests -class $N.LauncherTests" }
}
$p = Start-Process .\xunit.console.exe -ArgumentList "Fluira.Tests.dll -parallel none -nologo $a" -PassThru -NoNewWindow -RedirectStandardOutput "$env:TEMP\dice.txt" -RedirectStandardError "$env:TEMP\mal.txt"
$null = $p.Handle; if (-not $p.WaitForExit(400000)) { 'PARADO'; Stop-Process -Id $p.Id -Force }
'RESULTADO'
Get-Content "$env:TEMP\dice.txt" -Encoding UTF8 | Select-Object -Last 60
Get-Content "$salida\medidas.txt" -Encoding UTF8 -ErrorAction Ignore | ForEach-Object { "MEDIDA $_" }
Get-Content "$salida\tirones.txt" -Encoding UTF8 -ErrorAction Ignore | ForEach-Object { "MEDIDA $_" }
