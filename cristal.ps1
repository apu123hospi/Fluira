# El cristal de la ventana con el fondo animado de otro programa: la foto tiene que ser la suya, y el «Cristal real» enseñar lo que hay detrás de verdad. Y la nieve.
#     ./cristal.ps1 -Fluira Fluira.exe [-Fondo]    (con -Fondo, solo lo del fondo)
param([string] $Fluira = './Fluira.exe', [switch] $Fondo)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -TypeDefinition (Get-Content vigia.cs -Raw)
[Vigia]::SetProcessDPIAware() | Out-Null
$salida = "$PWD\salida"; $suyo = "$env:LOCALAPPDATA\Fluira 5"
New-Item -ItemType Directory -Force $salida, $suyo | Out-Null
try { Set-DisplayResolution -Width 1920 -Height 1080 -Force | Out-Null } catch {}
Start-Sleep 2
$script:fallos = 0
function Mira($bien, $texto) { if ($bien) { "OK: $texto" } else { "FALLO: $texto"; $script:fallos++ } }
function Foto($nombre) {
    $z = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds; $f = New-Object System.Drawing.Bitmap $z.Width, $z.Height
    $g = [System.Drawing.Graphics]::FromImage($f); $g.CopyFromScreen($z.Location, [System.Drawing.Point]::Empty, $z.Size); $g.Dispose()
    $f.Save("$salida\$nombre.png"); $script:foto = $f
}
# El color medio de la columna, entre los nombres y la miniatura: ahí no hay nada escrito.
function Medio($v) { $r = 0; $g = 0; $b = 0; $n = 0; for ($x = 60; $x -lt 220; $x += 8) { for ($y = 540; $y -lt 620; $y += 8) { $p = $script:foto.GetPixel($v[0] + $x, $v[1] + $y); $r += $p.R; $g += $p.G; $b += $p.B; $n++ } }; , @([int]($r / $n), [int]($g / $n), [int]($b / $n)) }
function Abre($ajustes) {
    Get-Process Fluira -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2
    $ajustes | Set-Content "$suyo\ajustes.json"
    Start-Process $Fluira; Start-Sleep 12
    $script:yo = @(Get-Process Fluira | Sort-Object StartTime)[0].Id
    $script:v = [Vigia]::Window('Fluira5Ventana'); "ventana: $($script:v -join ',')"
}
function Gasta($texto) { $p = Get-Process -Id $script:yo; $antes = $p.TotalProcessorTime; Start-Sleep 5; $p = Get-Process -Id $script:yo; "$texto gasta $([int](($p.TotalProcessorTime - $antes).TotalMilliseconds / 50)) % de un núcleo, dibujando sin tarjeta gráfica; $([int]($p.WorkingSet64 / 1MB)) MB" }

$pinta = Start-Process powershell -PassThru -WindowStyle Hidden '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "$PWD\fondo.ps1" -RedirectStandardError "$salida\fondo.txt"; Start-Sleep 12; Foto 'fondo'; Get-Content "$salida\fondo.txt"
$c = Medio @(1000, 300, 900, 600); Mira ($c[2] -gt 100 -and $c[0] -gt $c[1]) "el fondo de mentira se ve: $c"
Abre '{"seen":true,"welcomed":true,"live":false,"tongue":"Spanish","comets":"None"}'
# El fondo va a franjas: se mira en toda la ventana, no en un solo sitio.
Foto 'foto'; $rojos = 0; for ($x = 20; $x -lt $v[2] - 20; $x += 24) { for ($y = 20; $y -lt $v[3] - 20; $y += 24) { $p = $script:foto.GetPixel($v[0] + $x, $v[1] + $y); if ($p.R -gt $p.G + 60) { $rojos++ } } }; "puntos rosas: $rojos"
Mira ($rojos -gt 200) 'con «Translúcido» se ve el fondo del otro programa'
if ($Fondo) { Get-Content "$suyo\registro.txt" -Encoding UTF8 | Select-Object -Last 12; Get-Process Fluira | Stop-Process -Force; exit $script:fallos }

# Un aviso de Bloq Mayús y una notificación de prueba, con el cristal de siempre y con el real.
$env:FLUIRA_FOTO = '1'
foreach ($m in 'Humo', 'Real') {
    Abre ('{"seen":true,"welcomed":true,"live":true,"direct":false,"tongue":"Spanish","comets":"None","paint":{"material":"' + $m + '"},"toasts":{"on":true,"isle":false,"seconds":6}}')
    [System.Windows.Forms.SendKeys]::SendWait('{CAPSLOCK}'); Start-Sleep 4; Foto "aviso-$m"; [System.Windows.Forms.SendKeys]::SendWait('{CAPSLOCK}')
}

# Detrás, una ventana verde: solo se puede ver mirando la pantalla de verdad.
$verde = Start-Process powershell -PassThru -WindowStyle Hidden '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "$PWD\verde.ps1"
Start-Sleep 6
foreach ($m in 'Real', 'Bare', 'Clear', 'Soft') {
    Abre ('{"seen":true,"welcomed":true,"live":true,"tongue":"Spanish","comets":"None","sheet":"' + $m + '"}')
    Foto "detras-$m"; $c = Medio $v; "color: $c"
    Mira ($c[1] -gt $c[0] + 12 -and $c[1] -gt $c[2] + 12) "con «$m» se ve la ventana que hay detrás"
}
Stop-Process $verde -Force; Remove-Item Env:FLUIRA_FOTO
Abre '{"seen":true,"welcomed":true,"live":true,"tongue":"Spanish","comets":"None"}'
Gasta 'con «Translúcido» y un fondo que se mueve'
Abre '{"seen":true,"welcomed":true,"live":true,"tongue":"Spanish","comets":"None","sheet":"Real"}'
Gasta 'con «Cristal real» y un fondo que se mueve'
Stop-Process $pinta -Force; Start-Sleep 3
Gasta 'con «Cristal real» y el fondo quieto'
Mira (Get-Process -Id $script:yo -ErrorAction SilentlyContinue) 'sigue abierta'

Abre '{"seen":true,"welcomed":true,"live":false,"tongue":"Spanish","snow":{"on":true,"through":true}}'
Foto 'nieve-12'; Start-Sleep 30; Foto 'nieve-42'
'--- registro'; Get-Content "$suyo\registro.txt" -Encoding UTF8 | Select-Object -Last 60
Get-Process Fluira | Stop-Process -Force
if ($script:fallos) { exit 1 }
