# El cristal de la ventana con el fondo animado de otro programa: la foto tiene que ser la suya, y el «Cristal real» enseñar lo que hay detrás de verdad. Y la nieve.
#     ./cristal.ps1 -Fluira Fluira.exe
param([string] $Fluira = './Fluira.exe')
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -TypeDefinition (Get-Content vigia.cs -Raw)
[Vigia]::SetProcessDPIAware() | Out-Null
$salida = "$PWD\salida"; $suyo = "$env:LOCALAPPDATA\Fluira 5"
New-Item -ItemType Directory -Force $salida, $suyo | Out-Null
Add-Type -TypeDefinition (Get-Content fondo.cs -Raw) -ReferencedAssemblies System.Windows.Forms, System.Drawing -OutputAssembly "$PWD\Fondo.exe" -OutputType WindowsApplication -IgnoreWarnings
try { Set-DisplayResolution -Width 1920 -Height 1080 -Force | Out-Null } catch {}
Start-Sleep 2
$script:fallos = 0
function Mira($bien, $texto) { if ($bien) { "OK: $texto" } else { "FALLO: $texto"; $script:fallos++ } }
function Foto($nombre) {
    $z = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds; $f = New-Object System.Drawing.Bitmap $z.Width, $z.Height
    $g = [System.Drawing.Graphics]::FromImage($f); $g.CopyFromScreen($z.Location, [System.Drawing.Point]::Empty, $z.Size); $g.Dispose()
    $f.Save("$salida\$nombre.png"); $script:foto = $f
}
# El color medio de la parte de abajo de la columna, donde no hay nada escrito.
function Medio($v) { $r = 0; $g = 0; $b = 0; $n = 0; for ($x = 60; $x -lt 220; $x += 8) { for ($y = 130; $y -lt 190; $y += 8) { $p = $script:foto.GetPixel($v[0] + $x, $v[1] + $v[3] - $y); $r += $p.R; $g += $p.G; $b += $p.B; $n++ } }; , @([int]($r / $n), [int]($g / $n), [int]($b / $n)) }
function Abre($ajustes) {
    Get-Process Fluira -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2
    $ajustes | Set-Content "$suyo\ajustes.json"
    Start-Process $Fluira; Start-Sleep 12
    $script:yo = @(Get-Process Fluira | Sort-Object StartTime)[0].Id
    $script:v = [Vigia]::Window('Fluira5Ventana'); "ventana: $($script:v -join ',')"
}
function Gasta($texto) { $p = Get-Process -Id $script:yo; $antes = $p.TotalProcessorTime; Start-Sleep 5; $p = Get-Process -Id $script:yo; "$texto gasta $([int](($p.TotalProcessorTime - $antes).TotalMilliseconds / 50)) % de un núcleo, dibujando sin tarjeta gráfica; $([int]($p.WorkingSet64 / 1MB)) MB" }

Start-Process ./Fondo.exe; Start-Sleep 4; Foto 'fondo'
$c = Medio @(300, 300, 900, 600); Mira ($c[2] -gt 100 -and $c[0] -gt $c[1]) "el fondo de mentira se ve: $c"
Abre '{"seen":true,"welcomed":true,"live":false,"tongue":"Spanish","comets":"None"}'
Foto 'foto'; $c = Medio $v; "color: $c"
Mira ($c[0] -gt $c[1] + 12) 'con «Translúcido» se ve el fondo del otro programa'

# Un aviso de Bloq Mayús y una notificación de prueba, con el cristal de siempre y con el real.
$env:FLUIRA_FOTO = '1'
foreach ($m in 'Humo', 'Real') {
    Abre ('{"seen":true,"welcomed":true,"live":true,"direct":false,"tongue":"Spanish","comets":"None","paint":{"material":"' + $m + '"},"toasts":{"on":true,"isle":false,"seconds":6}}')
    [System.Windows.Forms.SendKeys]::SendWait('{CAPSLOCK}'); Start-Sleep 2; Foto "aviso-$m"; [System.Windows.Forms.SendKeys]::SendWait('{CAPSLOCK}')
}

# Detrás, una ventana verde: solo se puede ver mirando la pantalla de verdad.
$verde = Start-Process powershell -PassThru '-NoProfile', '-Command', 'Add-Type -AssemblyName System.Windows.Forms; $f = New-Object System.Windows.Forms.Form; $f.BackColor = "Lime"; $f.StartPosition = "Manual"; $f.Bounds = New-Object System.Drawing.Rectangle 100, 60, 1700, 880; $f.ShowInTaskbar = $false; $f.Add_Shown({ $f.SendToBack() }); [System.Windows.Forms.Application]::Run($f)'
Start-Sleep 4
$env:FLUIRA_FOTO = '1'
Abre '{"seen":true,"welcomed":true,"live":true,"tongue":"Spanish","comets":"None","sheet":"Real"}'
Foto 'real'; $c = Medio $v; "color: $c"
Mira ($c[1] -gt $c[0] + 20 -and $c[1] -gt $c[2] + 20) 'con «Cristal real» se ve la ventana que hay detrás'
Stop-Process $verde -Force; Remove-Item Env:FLUIRA_FOTO
Abre '{"seen":true,"welcomed":true,"live":true,"tongue":"Spanish","comets":"None","sheet":"Real"}'
Gasta 'con «Cristal real» y un fondo que se mueve'
Get-Process Fondo | Stop-Process -Force; Start-Sleep 3
Gasta 'con «Cristal real» y el fondo quieto'
Mira (Get-Process -Id $script:yo -ErrorAction SilentlyContinue) 'sigue abierta'

Abre '{"seen":true,"welcomed":true,"live":false,"tongue":"Spanish","snow":{"on":true}}'
Foto 'nieve-12'; Start-Sleep 30; Foto 'nieve-42'
'--- registro'; Get-Content "$suyo\registro.txt" -Encoding UTF8 | Select-Object -Last 60
Get-Process Fluira | Stop-Process -Force
if ($script:fallos) { exit 1 }
