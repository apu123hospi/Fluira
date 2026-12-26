param([string] $Parte)
$ErrorActionPreference = 'Continue'
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$aqui = $PSScriptRoot; $salida = "$aqui\salida"; New-Item -ItemType Directory -Force $salida | Out-Null
$sonda = "$aqui\sonda\Fluira.Tests.exe"
& $sonda pantalla 1600 900
& $sonda esconde
$que, $escala = $Parte -split '-'
if ($escala) { & $sonda escala $escala; Start-Sleep 3 }
$env:SCREENSHOTS = $salida; $env:IDIOMA = 'Spanish'
# Un fondo de pantalla claro, para que se note si algo se oscurece; y encima, si se pide, uno animado de otro programa.
Add-Type -AssemblyName System.Drawing
Add-Type -Namespace W -Name P -MemberDefinition '[DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern bool SystemParametersInfoW(uint action, uint size, string value, uint flags);'
$claro = "$env:TEMP\fondo-claro.bmp"; $dibujo = [Drawing.Bitmap]::new(1600, 900); $lienzo = [Drawing.Graphics]::FromImage($dibujo)
$tinta = [Drawing.Drawing2D.LinearGradientBrush]::new([Drawing.Rectangle]::new(0, 0, 1600, 900), [Drawing.Color]::FromArgb(120, 205, 255), [Drawing.Color]::FromArgb(255, 190, 120), 20)
$lienzo.FillRectangle($tinta, 0, 0, 1600, 900); $dibujo.Save($claro, [Drawing.Imaging.ImageFormat]::Bmp)
[W.P]::SystemParametersInfoW(0x14, 0, $claro, 3) | Out-Null
Start-Sleep 2
if ($que -in 'escenario','piezas') { & $sonda $que $salida | ForEach-Object { "RESULTADO $_" }; exit 0 }
if ($que -like '*fondo') {
  $que = $que -replace 'fondo$', ''
  Start-Process $sonda -ArgumentList 'fondo', 'Flipped', 'Plain', '500' -WindowStyle Hidden -RedirectStandardOutput "$salida\fondo.txt"
  Start-Sleep 4
  Get-Content "$salida\fondo.txt" | Out-Host
}
if ($que -in 'salir', 'salirvieja') {
  if ($que -eq 'salirvieja') { Copy-Item "$aqui\vieja\Fluira.exe" "$aqui\pruebas\Fluira.exe" -Force }
  $env:TIRONES = 'todo salir'; Set-Location "$aqui\pruebas"
  1..14 | ForEach-Object { $todo = & .\xunit.console.exe Fluira.Tests.dll -parallel none -nologo -method Fluira.Tests.StallTests.Where_the_window_stutters 2>&1; "RESULTADO $_ sale con $LASTEXITCODE $(($todo | Select-String 'Unhandled|at MS') -join ' ')" }
  exit 0
}
$barra = 'Fluira.Tests.BarWindowsTests'; $zonas = 'Fluira.Tests.BarZoneTests'; $todo = 'Fluira.Tests.DesktopTests'
$cuales = switch ($que) {
  'clics' { "$zonas.Every_button_answers_in_its_whole_place"; 'a_full_bar', 'a_dock', 'a_floating_bar', 'islands', 'pills' | ForEach-Object { "$zonas.Clicks_count_up_to_the_edges_of_$_" } }
  'inicio' { "$barra.The_preview_is_not_left_behind_start"; "$barra.The_preview_of_several_windows_is_not_left_behind_start"; "$todo.Opening_start_is_noticed_without_the_keyboard" }
  'barra' { 'The_cross_of_a_preview_closes_its_window', 'A_window_that_asks_something_comes_forward', 'A_capture_does_not_hide_the_bar', 'Icons_are_dragged_to_another_place', 'Open_ones_go_to_the_right' | ForEach-Object { "$barra.$_" } }
  'ventana' { 'Pages_exist_only_while_they_are_needed', 'Released_pages_stop_listening', 'A_hidden_window_leaves_and_comes_back' | ForEach-Object { "Fluira.Tests.FootprintTests.$_" } }
  'alternar' { "$todo.Alt_tab_is_fluiras_own" }
  'disenos' { 'Fluira.Tests.SwitcherScreenTests.Every_design_shows_the_windows_whole' }
  'ritmo' { 'Fluira.Tests.SwitcherScreenTests.Windows_move_at_the_pace_of_the_monitor' }
  'oscuro' { "$barra.Nothing_goes_dark_when_changing_window_from_the_bar" }
  'vuelve' { 'Fluira.Tests.SwitcherScreenTests.A_minimized_window_comes_with_one_animation_only'; 'Fluira.Tests.SwitcherScreenTests.Windows_of_other_programs_can_be_kept_still' }
  'vuelvevieja' { Copy-Item "$aqui\vieja\Fluira.exe" "$aqui\pruebas\Fluira.exe" -Force; 'Fluira.Tests.SwitcherScreenTests.A_minimized_window_comes_with_one_animation_only' }
  'tirones' { $env:TIRONES = 'nada abrir'; 'Fluira.Tests.StallTests.Where_the_window_stutters' }
  'tironestodo' { $env:TIRONES = 'todo abrir'; 'Fluira.Tests.StallTests.Where_the_window_stutters' }
  'tiempos' { $env:SPEED = '1'; 'Fluira.Tests.SpeedTests.Where_the_time_of_a_page_goes' }
  'tironesensayado' { $env:TIRONES = 'todo ensayado abrir'; 'Fluira.Tests.StallTests.Where_the_window_stutters' }
  'tironesvieja' { Copy-Item "$aqui\vieja\Fluira.exe" "$aqui\pruebas\Fluira.exe" -Force; $env:TIRONES = 'todo abrir'; 'Fluira.Tests.StallTests.Where_the_window_stutters' }
  'formas' { 'Fluira.Tests.SketchTests.A_page_shows_its_shapes_first' }
  'sombra' { "$barra.The_preview_stays_while_the_mouse_is_still" }
  'sombravieja' { Copy-Item "$aqui\vieja\Fluira.exe" "$aqui\pruebas\Fluira.exe" -Force; "$barra.The_preview_stays_while_the_mouse_is_still" }
  'pasos' { "$todo.The_screen_passes_from_one_window_to_another" }
  'escritorio' { 'Windows_are_previewed_from_the_bar', 'The_taskbar_takes_the_place_of_the_one_of_Windows_and_gives_it_back', 'Any_program_can_be_pinned', 'Other_bars_still_get_their_space', 'The_arrow_shows_the_icons_of_other_programs' | ForEach-Object { "$todo.$_" } }
}
Set-Location "$aqui\pruebas"
& .\xunit.console.exe Fluira.Tests.dll -parallel none -nologo -verbose -xml "$salida\$Parte.xml" ($cuales | ForEach-Object { '-method', $_ })
$r = $LASTEXITCODE
([xml](Get-Content "$salida\$Parte.xml" -Raw)).SelectNodes('//test') | ForEach-Object { "RESULTADO $($_.result) $([math]::Round([double]$_.time, 1)) s $($_.method)"; if ($_.output) { $_.output.InnerText } ; if ($_.failure) { "FALLO " + $_.failure.message.InnerText } }
Get-Content "$salida\t-pasos.txt" -ErrorAction Ignore | ForEach-Object { "MUEVE $_" }
Get-Content "$salida\tirones.txt" -ErrorAction Ignore | ForEach-Object { "MUEVE $_" }
exit $r
