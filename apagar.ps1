# El menú de apagar del Inicio, con una actualización esperando, y al final reinicia de verdad: si después de eso sigue escribiendo, no ha podido.
param([string] $Fluira = './Fluira.exe')
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -TypeDefinition (Get-Content "$PSScriptRoot/vigia.cs" -Raw)
[Vigia]::SetProcessDPIAware() | Out-Null
New-Item -ItemType Directory -Force salida | Out-Null
try { Set-DisplayResolution -Width 1920 -Height 1080 -Force | Out-Null } catch {}
$suyo = "$env:LOCALAPPDATA\Fluira 5"; New-Item -ItemType Directory -Force $suyo | Out-Null
function Foto($nombre) {
    $z = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds; $f = New-Object System.Drawing.Bitmap $z.Width, $z.Height
    $g = [System.Drawing.Graphics]::FromImage($f); $g.CopyFromScreen($z.Location, [System.Drawing.Point]::Empty, $z.Size)
    $f.Save("$PWD\salida\$nombre.png"); $g.Dispose(); $f.Dispose()
}
$clave = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired'
"había una esperando: $(Test-Path $clave)"
New-Item $clave -Force | Out-Null
'{"seen":true,"welcomed":true,"live":false,"tongue":"Spanish","mode":{"on":true}}' | Set-Content "$suyo\ajustes.json"
Start-Process $Fluira; Start-Sleep 14
[Vigia]::Win(); foreach ($n in 1..3) { Start-Sleep 1; Foto "abre-$n" }; Start-Sleep 9; Foto 'inicio'
# El punto naranja dice dónde está el botón.
$f = New-Object System.Drawing.Bitmap "$PWD\salida\inicio.png"; $x = @(); $y = @()
for ($j = 300; $j -lt $f.Height; $j++) { for ($i = 0; $i -lt $f.Width; $i++) { $p = $f.GetPixel($i, $j); if ([Math]::Abs($p.R - 240) -lt 4 -and [Math]::Abs($p.G - 160) -lt 4 -and [Math]::Abs($p.B - 48) -lt 4) { $x += $i; $y += $j } } }
$f.Dispose()
if ($x.Count -lt 20) { "FALLO: no se ve el punto ($($x.Count))"; Get-Content "$suyo\registro.txt" -Encoding UTF8; exit 1 }
$px = ($x | Measure-Object -Average).Average; $py = ($y | Measure-Object -Average).Average
"OK: el punto está en $px, $py"
[Vigia]::Start("$PWD\salida\delante.txt"); Start-Sleep 1
# Sin tarjeta gráfica se dibuja a menos de una imagen por segundo: el ratón llega antes y espera, o el clic pasa a lo de detrás.
function Pulsa($x, $y) { [System.Windows.Forms.Cursor]::Position = New-Object System.Drawing.Point ([int]$x), ([int]$y); Start-Sleep 3; [Vigia]::Click([int]$x, [int]$y) }
Pulsa ($px - 14) ($py + 14); Start-Sleep 3; Foto 'menu'; [Vigia]::Stop()
'--- delante'; Get-Content salida/delante.txt -Encoding UTF8
'listo' | Set-Content salida/listo.txt
if ($env:REINICIA) {
    'pulsa «Actualizar y reiniciar»'; Pulsa ($px - 114) ($py - 100)
    Start-Sleep 90; 'FALLO: sigue encendido'; Foto 'sigue'; Get-Content "$suyo\registro.txt" -Encoding UTF8; exit 1
}
