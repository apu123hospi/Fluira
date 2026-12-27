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
if ($que -like 'saltos*' -or $que -like 'salir*') {
  if ($que -like '*vieja') { Copy-Item "$aqui\vieja\Fluira.exe" "$aqui\pruebas\Fluira.exe" -Force }
  $env:TIRONES = if ($que -like 'salir*') { 'todo salir' } elseif ($que -like '*blando*') { 'todo sin tarjeta alternar' } else { 'todo alternar' }
  $volcados = "$env:TEMP\volcados"; New-Item -ItemType Directory -Force $volcados | Out-Null
  $wer = 'HKLM:\SOFTWARE\Microsoft\Windows\Windows Error Reporting\LocalDumps'; New-Item -Force $wer | Out-Null
  New-ItemProperty $wer DumpFolder -Value $volcados -PropertyType ExpandString -Force | Out-Null; New-ItemProperty $wer DumpType -Value 2 -PropertyType DWord -Force | Out-Null
  if ($que -like '*pila*') { # Cada trozo de memoria, con guarda: lo que se salga falla en el acto, y no después.
    $ifeo = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\xunit.console.exe'; New-Item -Force $ifeo | Out-Null
    New-ItemProperty $ifeo GlobalFlag -Value 0x02000000 -PropertyType DWord -Force | Out-Null; New-ItemProperty $ifeo PageHeapFlags -Value 3 -PropertyType DWord -Force | Out-Null
  }
  Set-Location "$aqui\pruebas"
  $registros = { Get-ChildItem $env:LOCALAPPDATA, $env:TEMP, $aqui -Recurse -Filter error.log -ErrorAction Ignore | ForEach-Object { "== $($_.FullName)"; Get-Content $_.FullName -Encoding UTF8 -TotalCount 70; Remove-Item $_.FullName } }
  $cdb = 'C:\Program Files (x86)\Windows Kits\10\Debuggers\x64\cdb.exe'
  $(if ($que -like '*pila*') { 1..2 } else { 1..3 }) | ForEach-Object {
    $p = Start-Process .\xunit.console.exe -ArgumentList 'Fluira.Tests.dll -parallel none -nologo -method Fluira.Tests.StallTests.Where_the_window_stutters' -PassThru -NoNewWindow -RedirectStandardOutput "$env:TEMP\dice.txt" -RedirectStandardError "$env:TEMP\dice2.txt"
    $null = $p.Handle
    if ($p.WaitForExit($(if ($que -like '*pila*') { 170000 } else { 115000 }))) { "RESULTADO $_ sale con $($p.ExitCode)" }
    else {
      "RESULTADO $_ PARADO"
      if (Test-Path $cdb) { & $cdb -p $p.Id -pv -c ".dump /ma $volcados\parado$_.dmp; q" 2>&1 | Select-Object -Last 2 }
      Stop-Process -Id $p.Id -Force
    }
    Get-Content "$env:TEMP\dice.txt", "$env:TEMP\dice2.txt" -ErrorAction Ignore | Select-Object -Last 16 | ForEach-Object { "  $_" }
    Get-Content "$salida\tirones.txt" -ErrorAction Ignore | Select-Object -Last 3 | ForEach-Object { "  $_" }
    Remove-Item "$salida\tirones.txt" -ErrorAction Ignore
    & $registros
  }
  Get-ChildItem $env:LOCALAPPDATA -Recurse -Filter error.log -ErrorAction Ignore | ForEach-Object { "== $_"; Get-Content $_.FullName -TotalCount 60 }
  $cdb = Get-ChildItem 'C:\Program Files (x86)\Windows Kits\10\Debuggers\x64\cdb.exe' -ErrorAction Ignore
  "depurador: $cdb; volcados: $((Get-ChildItem $volcados).Name -join ' ')"
  Get-ChildItem $volcados | Sort-Object { $_.Name -notlike 'parado*' } | Select-Object -First 2 | ForEach-Object {
    "== volcado $($_.Name)"
    & $cdb -z $_.FullName -y 'srv*C:\simbolos*https://msdl.microsoft.com/download/symbols' -c '.loadby sos clr; .lastevent; .ecxr; k 40; !pe; !threads; ~*e !clrstack; ~*k 22; q' 2>&1 | Select-Object -First 900
    "== fin"
  }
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
