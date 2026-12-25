# De la 3.9.2 publicada a la 3.10.0 preparada, como le va a pasar a quien la tenga: se baja sola, se comprueba y ocupa su sitio.
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$aqui = $PSScriptRoot; $salida = "$aqui\salida"; New-Item -ItemType Directory -Force $salida | Out-Null
& "$aqui\Fluira.Tests.exe" pantalla 1920 1080; Start-Sleep 1; & "$aqui\Fluira.Tests.exe" esconde
$casa = "$env:LOCALAPPDATA\Fluira"; New-Item -ItemType Directory -Force $casa, C:\fluira | Out-Null
Copy-Item "$aqui\actualiza\vieja\Fluira.exe" C:\fluira\Fluira.exe
'{"Mode":1,"Minimum":"3.9.2"}' | Set-Content "$casa\actualizaciones.json" -Encoding utf8
'{"Enabled":true}' | Set-Content "$casa\barra.json" -Encoding utf8
'{"Enabled":true}' | Set-Content "$casa\reloj.json" -Encoding utf8
'{"Enabled":true,"Pets":[{"Called":"Prueba"}]}' | Set-Content "$casa\mascotas.json" -Encoding utf8
$sitio = Start-Process python -ArgumentList '-m', 'http.server', '8394', '--bind', '127.0.0.1', '--directory', "$aqui\actualiza\nueva" -PassThru -RedirectStandardError "$salida\sitio.txt" -NoNewWindow
Start-Sleep 2
function Version { (Get-Item C:\fluira\Fluira.exe).VersionInfo.FileVersion }
"antes: $(Version)"
$reloj = [Diagnostics.Stopwatch]::StartNew()
Start-Process C:\fluira\Fluira.exe -ArgumentList '--actualizar-desde', 'http://127.0.0.1:8394/version.json'
while ((Version) -notlike '3.10*' -and $reloj.Elapsed.TotalSeconds -lt 100) { Start-Sleep 1 }
"a los $([int]$reloj.Elapsed.TotalSeconds) s: $(Version)"
Start-Sleep 14
"huella: $((Get-FileHash C:\fluira\Fluira.exe).Hash)"
"huella anunciada: $((Get-Content "$aqui\actualiza\nueva\version.json" -Raw | ConvertFrom-Json).sha256)"
Get-CimInstance Win32_Process -Filter "Name like 'Fluira%'" | ForEach-Object { "en marcha: $($_.ProcessId) $($_.CommandLine)" }
"carpeta del programa: $((Get-ChildItem C:\fluira).Name -join ', ')"
"ajustes: $((Get-ChildItem $casa).Name -join ', ')"
"actualizaciones: $(Get-Content "$casa\actualizaciones.json" -Raw)"
"la mascota se llama: $((Get-Content "$casa\mascotas.json" -Raw | ConvertFrom-Json).Pets[0].Called); barra encendida: $((Get-Content "$casa\barra.json" -Raw | ConvertFrom-Json).Enabled)"
if (Test-Path "$casa\error.log") { 'ERRORES:'; Get-Content "$casa\error.log" -TotalCount 40 }
Get-Content "$salida\sitio.txt" | Select-Object -First 8
& "$aqui\Fluira.Tests.exe" foto "$salida\tras-actualizar.jpg"
Stop-Process -Id $sitio.Id
