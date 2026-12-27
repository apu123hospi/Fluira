param([string] $Parte)
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$aqui = $PSScriptRoot; $salida = "$aqui\salida"; New-Item -ItemType Directory -Force $salida | Out-Null
$env:IDIOMA = 'Spanish'
$que = switch ($Parte) {
  'piezas' { '', '-method Fluira.Tests.SpeedTests.Something_that_moves_spends' }
  'relojes' { 'Nada,Reloj,Isla,Barra', '-method Fluira.Tests.SpeedTests.Things_on_the_desktop_spend' }
  'mascotas' { 'Una mascota,Seis mascotas', '-method Fluira.Tests.SpeedTests.Things_on_the_desktop_spend' }
  'nieve' { 'Nieve,Todo', '-method Fluira.Tests.SpeedTests.Things_on_the_desktop_spend' }
}
$env:MIDE = $que[0]
Copy-Item "$aqui\pruebas" "$aqui\viejas" -Recurse; Copy-Item "$aqui\antes\*" "$aqui\viejas" -Force
foreach ($v in 'viejas', 'pruebas') {
  $env:SCREENSHOTS = "$salida\$v"; New-Item -ItemType Directory -Force $env:SCREENSHOTS | Out-Null; Set-Location "$aqui\$v"
  $p = Start-Process .\xunit.console.exe -ArgumentList "Fluira.Tests.dll -parallel none -nologo $($que[1])" -PassThru -NoNewWindow -RedirectStandardOutput "$env:TEMP\dice.txt"
  $null = $p.Handle; if (-not $p.WaitForExit(200000)) { 'PARADO'; Stop-Process -Id $p.Id -Force }
  Get-Content "$env:TEMP\dice.txt" -Encoding UTF8 | Select-Object -Last 8
  Get-Content "$env:SCREENSHOTS\medidas.txt" -Encoding UTF8 -ErrorAction Ignore | ForEach-Object { "MEDIDA $v $_" }
}
