param([string] $Parte)
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$aqui = $PSScriptRoot; $salida = "$aqui\salida"; New-Item -ItemType Directory -Force $salida | Out-Null
$env:IDIOMA = 'Spanish'; $env:SCREENSHOTS = $salida
if ($Parte -match '^(desk|barra|paneles|dentro|iman|fondo|cambio|ritmo|previa|captura|nuevas|letra$|lag|widgets)') { & "$aqui\efectos.ps1" | Out-Null; & "$aqui\sonda\Fluira.Tests.exe" esconde }
Set-Location "$aqui\$(if ($Parte -like '*vieja') { 'pruebas316' } else { 'pruebas' })"
$mt = Get-ChildItem 'C:\Program Files (x86)\Windows Kits\10\bin\*\x64\mt.exe' | Select-Object -Last 1
if ($Parte -like 'mando*') { & $mt.FullName -nologo -manifest "$aqui\fluira.manifest" '-outputresource:xunit.console.exe;#1' }
if ($Parte -like 'menus-indice') { Set-Service WSearch -StartupType Manual; Start-Service WSearch; Get-Service WSearch | Out-String }
$N = 'Fluira.Tests'
$veces = 1
if ($Parte -like 'motor*') { # Un fondo dibujado por la grafica, colgado del escritorio, como los de Wallpaper Engine.
  $como = $Parte -split '-'
  Start-Process "$aqui\sonda\Fluira.Tests.exe" -ArgumentList 'fondo', $como[1], $como[2], '300' -WindowStyle Hidden -RedirectStandardOutput "$salida\fondo.txt"; Start-Sleep 5; Get-Content "$salida\fondo.txt" }
switch -Wildcard ($Parte) {
  'motor*'  { $a = '-method Fluira.Tests.ScreenshotTests.The_window_for_the_public_page' }
  'nuevas'  { $a = '-method Fluira.Tests.DesktopTests.The_small_desktop_shows_the_wallpaper_of_other_programs -method Fluira.Tests.DesktopTests.The_pill_is_right_behind_the_chosen_page'; $veces = 2 }
  'letra'   { $a = "-method $N.DesktopTests.The_big_lyrics_take_the_place_of_the_wallpaper_while_music_plays -method $N.DesktopTests.The_page_of_the_big_lyrics_shows_them_moving -class $N.VerseTests" }
  'limites' { $a = "-class $N.MaxTests -class $N.LanguageTests -class $N.EnglishTests -class $N.DeskTests -class $N.WindowsTests -class $N.IslandTests -class $N.UpgradeTests -class $N.PresetTests" }
  'resto'   { $a = "-class $N.HubTests -class $N.PowerTests -class $N.SketchTests -class $N.LookTests -class $N.WallpaperTests" }
  'mando*'  { $a = '-method Fluira.Tests.DesktopTests.The_pad_for_viewers_is_always_behind_its_cover'; $veces = 3 }
  'iman*'   { $a = '-method Fluira.Tests.DesktopTests.Music_widget_follows_the_hand_without_jumps'; $veces = 3 }
  'ritmo*'  { $a = '-method Fluira.Tests.SwitcherScreenTests.Windows_move_at_the_pace_of_the_monitor'; $veces = 2 }
  'tema-*'  { $env:TEMAS = ($Parte -split '-')[1]; $a = "-method $N.ThemeTests.Every_page_reads_well -method $N.ThemeTests.Every_piece_can_be_drawn_at_any_size" }
  'temas'   { $a = "-method $N.ThemeTests.The_desktop_page_settles_at_any_height -method $N.ThemeTests.The_previews_of_the_desktop_stay_the_same -method $N.ThemeTests.Only_the_main_window_wears_the_theme -method $N.ThemeTests.A_released_window_takes_its_theme_with_it -method $N.ThemeTests.Changing_the_theme_leaves_nothing_of_the_last_one -method $N.ThemeTests.Every_key_of_a_theme_replaces_a_usual_one" }
  'paginas' { $a = "-method $N.ScreenshotTests.Every_customizable_page_renders" }
  'toque'   { $a = "-class $N.TouchTests" }
  'captura*' { $a = '-method Fluira.Tests.BarWindowsTests.A_capture_does_not_hide_the_bar'; $veces = 3 }
  'previa*' { $a = '-method Fluira.Tests.BarWindowsTests.The_preview_is_not_left_behind_start -method Fluira.Tests.BarWindowsTests.The_preview_of_several_windows_is_not_left_behind_start'; $veces = 3 }
  'fondo'   { $a = '-method Fluira.Tests.DesktopTests.The_wallpaper_plays_behind_everything -method Fluira.Tests.DesktopTests.A_file_that_is_not_a_video_is_explained' }
  'paneles' { $a = "-class $N.BarPagesTests -class $N.GlassCanvasTests -class $N.GlassTests" }
  'barra*'  { $a = "-class $N.BarWindowsTests" }
  'isla*' { $a = '-method Fluira.Tests.DesktopTests.The_island_opens_under_the_mouse_and_does_not_get_in_the_way'; $veces = 3 }
  'concierto*' { $a = "-class $N.ConcertTests" }
  'menus*' { $a = "-class $N.MenusTests -class $N.MenuDrawingTests -class $N.BarPagesTests -class $N.BarMenuTests" }
  'claras' { $a = "-class $N.ClearWindowTests" }
  'letra-hz*' { $a = "-method $N.SpeedTests.Lyrics_on_the_screen_move_with_the_monitor" }
  'chico' { $a = '-method Fluira.Tests.SwitcherScreenTests.A_small_window_comes_back_where_it_stays -method Fluira.Tests.SwitcherScreenTests.A_minimized_window_comes_with_one_animation_only' }
  'cambio*' { $a = "-class $N.SwitcherScreenTests" }
  'widgets' { $a = '-method Fluira.Tests.DesktopTests.Music_widget_shows_what_is_playing -method Fluira.Tests.DesktopTests.Music_widget_hides_for_a_while_and_comes_back -method Fluira.Tests.DesktopTests.Music_widget_hides_from_any_part -method Fluira.Tests.DesktopTests.Music_widget_keeps_the_mouse_with_a_transparent_background -method Fluira.Tests.DesktopTests.Music_widget_follows_the_hand_without_jumps -method Fluira.Tests.DesktopTests.The_clock_is_adjusted_from_the_desktop -method Fluira.Tests.DesktopTests.Every_clock_lives_on_the_desktop' }
  'desk1'  { $a = '-method Fluira.Tests.DesktopTests.A_pet_lives_on_the_desktop -method Fluira.Tests.DesktopTests.The_preview_has_snowballs_too -method Fluira.Tests.DesktopTests.Turning_it_off_for_a_moment_leaves_windows_as_it_was -method Fluira.Tests.DesktopTests.Opening_start_is_noticed_without_the_keyboard -method Fluira.Tests.DesktopTests.Music_widget_keeps_the_mouse_with_a_transparent_background -method Fluira.Tests.DesktopTests.The_island_tells_things_instead_of_the_toast -method Fluira.Tests.DesktopTests.Only_solid_windows_cover_the_desktop -method Fluira.Tests.DesktopTests.Cursors_are_installed_and_given_back' }
  'desk2*' { $a = '-method Fluira.Tests.DesktopTests.Six_pets_share_the_desktop -method Fluira.Tests.DesktopTests.Snow_settles_on_any_shape -method Fluira.Tests.DesktopTests.The_volume_is_shown_by_windows_or_by_fluira_but_never_by_both -method Fluira.Tests.DesktopTests.Any_program_can_be_pinned -method Fluira.Tests.DesktopTests.Music_widget_follows_the_hand_without_jumps -method Fluira.Tests.DesktopTests.The_volume_shows_in_the_island_or_in_windows_but_never_in_both -method Fluira.Tests.DesktopTests.Memory_is_cleaned_with_its_shortcut -method Fluira.Tests.DesktopTests.Windows_understands_every_cursor' }
  'desk3'  { $a = '-method Fluira.Tests.DesktopTests.The_screen_passes_from_one_window_to_another -method Fluira.Tests.DesktopTests.What_is_off_leaves_no_window -method Fluira.Tests.DesktopTests.The_taskbar_takes_the_place_of_the_one_of_Windows_and_gives_it_back -method Fluira.Tests.DesktopTests.Crosshair_is_in_the_exact_center_and_its_shortcut_hides_it -method Fluira.Tests.DesktopTests.The_clock_is_adjusted_from_the_desktop -method Fluira.Tests.DesktopTests.The_island_can_live_anywhere_on_the_edge -method Fluira.Tests.DesktopTests.Memory_is_cleaned_alone_when_it_fills_up -method Fluira.Tests.DesktopTests.Mouse_settings_are_read_and_written' }
  'desk4'  { $a = '-method Fluira.Tests.DesktopTests.Alt_tab_is_fluiras_own -method Fluira.Tests.DesktopTests.Streaming_from_the_overlay_asks_discord_for_permission -method Fluira.Tests.DesktopTests.The_arrow_shows_the_icons_of_other_programs -method Fluira.Tests.DesktopTests.Music_widget_shows_what_is_playing -method Fluira.Tests.DesktopTests.Every_clock_lives_on_the_desktop -method Fluira.Tests.DesktopTests.Every_island_lives_on_the_desktop -method Fluira.Tests.DesktopTests.Cleaning_takes_memory_only_from_what_is_not_protected -method Fluira.Tests.DesktopTests.Each_program_has_its_own_volume' }
  'desk5*'  { $a = '-method Fluira.Tests.DesktopTests.It_snows_on_the_desktop -method Fluira.Tests.DesktopTests.The_call_is_handled_from_the_overlay -method Fluira.Tests.DesktopTests.Other_bars_still_get_their_space -method Fluira.Tests.DesktopTests.Music_widget_hides_for_a_while_and_comes_back -method Fluira.Tests.DesktopTests.The_pad_for_viewers_is_always_behind_its_cover -method Fluira.Tests.DesktopTests.The_wallpaper_plays_behind_everything -method Fluira.Tests.DesktopTests.Every_memory_order_is_accepted_by_windows -method Fluira.Tests.DesktopTests.Changes_go_to_the_chosen_speaker' }
  'desk6'  { $a = '-method Fluira.Tests.DesktopTests.A_snowball_is_made_grabbed_and_thrown -method Fluira.Tests.DesktopTests.Caps_lock_shows_a_toast_that_goes_away -method Fluira.Tests.DesktopTests.Windows_are_previewed_from_the_bar -method Fluira.Tests.DesktopTests.Music_widget_hides_from_any_part -method Fluira.Tests.DesktopTests.The_island_opens_under_the_mouse_and_does_not_get_in_the_way -method Fluira.Tests.DesktopTests.A_file_that_is_not_a_video_is_explained -method Fluira.Tests.DesktopTests.Players_can_come_and_go -method Fluira.Tests.DesktopTests.Pill_moves_on_every_frame' }
  'dentro' { $a = "-class $N.InsideTests" }
  'fotos-es' { $a = "-method $N.ScreenshotTests.The_window_for_the_public_page" }
  'pagina-es' { Set-Culture es-ES; $a = "-method $N.ConcertTests.The_picture_for_the_public_page -method $N.MenuDrawingTests.The_picture_for_the_public_page" }
  'pagina-en' { $env:IDIOMA = 'English'; $a = "-method $N.ConcertTests.The_picture_for_the_public_page -method $N.MenuDrawingTests.The_picture_for_the_public_page" }
  'fotos-en' { $env:IDIOMA = 'English'; $a = "-method $N.ScreenshotTests.The_window_for_the_public_page" }
  'apagar'  { $a = "-method $N.DesktopTests.Turning_it_off_for_a_moment_leaves_windows_as_it_was -method $N.DesktopTests.The_volume_is_shown_by_windows_or_by_fluira_but_never_by_both" }
  'reposo1' { $env:TOCA = 'Pets,Desk,Clock,Lyrics'; $a = "-method $N.SpeedTests.A_page_opens" }
  'reposo2' { $env:TOCA = 'Lyrics,Discord,Toasts,Overlay,Crosshair,Performance,Memory,Screen,Sound,Network,Advice,Look,Footprint,Updates,Max'; $a = "-method $N.SpeedTests.A_page_opens" }
  'letras' { $env:LETRAS = 'calma'; $a = "-method $N.LyricsTests.Known_songs_have_their_lyrics" }
  'lag-con*' { $env:TIRONES = 'todo nuevas'; $a = "-method $N.StallTests.Where_the_window_stutters" }
  'lag-sin*' { $env:TIRONES = 'todo sin tarjeta nuevas'; $a = "-method $N.StallTests.Where_the_window_stutters" }
  'tirones' { $env:TIRONES = 'abrir'; $a = "-method $N.StallTests.Where_the_window_stutters" }
  'todo'    { $env:TIRONES = 'todo abrir'; $a = "-method $N.StallTests.Where_the_window_stutters" }
  'fotos'   { $a = "-method $N.ScreenshotTests.The_desktop_page_renders -method $N.ScreenshotTests.The_window_renders_in_the_dark -method $N.ScreenshotTests.The_window_renders_in_the_light" }
  'idi-*' { $env:IDIOMA = ($Parte -split '-')[1]; & "$aqui\efectos.ps1" | Out-Null
    $a = if ($Parte -like '*-a') { "-method $N.ScreenshotTests.Every_screen_renders -method $N.ScreenshotTests.Every_part_of_a_page_renders -method $N.ScreenshotTests.Clock_and_footprint_pages_render -method $N.ScreenshotTests.Pet_page_renders" }
      else { "-method $N.ScreenshotTests.Every_part_of_a_page_renders_in_the_second_group -method $N.ScreenshotTests.Every_part_of_a_page_renders_in_the_third_group -method $N.ScreenshotTests.Every_part_of_a_page_renders_in_the_fourth_group -method $N.ScreenshotTests.Max_page_renders -method $N.ScreenshotTests.The_sheet_of_a_game_renders" } }
  'pruebas' { $a = "-class $N.HubTests -class $N.PowerTests -class $N.MaxTests -class $N.SketchTests -class $N.LookTests -class $N.LauncherTests" }
}
foreach ($vez in 1..$veces) {
$p = Start-Process .\xunit.console.exe -ArgumentList "Fluira.Tests.dll -parallel none -nologo -xml $env:TEMP\r.xml $a" -PassThru -NoNewWindow -RedirectStandardOutput "$env:TEMP\dice.txt" -RedirectStandardError "$env:TEMP\mal.txt"
$null = $p.Handle; if (-not $p.WaitForExit(400000)) { 'PARADO'; Stop-Process -Id $p.Id -Force }
'RESULTADO'
Get-Content "$env:LOCALAPPDATA\Fluira\error.log" -Encoding UTF8 -ErrorAction Ignore | Select-Object -Last 60
Get-Content "$env:TEMP\dice.txt" -Encoding UTF8 | Select-Object -Last 60
if (Test-Path "$env:TEMP\r.xml") { ([xml](Get-Content "$env:TEMP\r.xml" -Raw -Encoding UTF8 -ErrorAction Ignore)).SelectNodes('//output') | ForEach-Object { $_.InnerText } }
Get-Content "$salida\medidas.txt" -Encoding UTF8 -ErrorAction Ignore | ForEach-Object { "MEDIDA $_" }
Get-Content "$salida\tirones.txt" -Encoding UTF8 -ErrorAction Ignore | ForEach-Object { "MEDIDA $_" }
}
