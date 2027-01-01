# Recorre Fluira entera en un Windows de verdad: cada página de su ventana, cada sitio de la barra y la isla, y con todos los adornos y los widgets puestos.
#     ./paseo.ps1 -Fluira Fluira.exe
param([string] $Fluira = 'Fluira.exe')
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -TypeDefinition (Get-Content vigia.cs -Raw)
[Vigia]::SetProcessDPIAware() | Out-Null
$salida = "$PWD\salida"; $suyo = "$env:LOCALAPPDATA\Fluira 5"
New-Item -ItemType Directory -Force $salida, $suyo | Out-Null
try { Set-DisplayResolution -Width 1920 -Height 1080 -Force | Out-Null } catch { "no se cambia la pantalla: $_" }
Start-Sleep 2
$script:fallos = 0
function Mira($bien, $texto) { if ($bien) { "OK: $texto" } else { "FALLO: $texto"; $script:fallos++ } }
function Foto($nombre) {
    $z = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds; $f = New-Object System.Drawing.Bitmap $z.Width, $z.Height
    $g = [System.Drawing.Graphics]::FromImage($f); $g.CopyFromScreen($z.Location, [System.Drawing.Point]::Empty, $z.Size)
    $f.Save("$salida\$nombre.jpg", [System.Drawing.Imaging.ImageFormat]::Jpeg); $g.Dispose(); $f.Dispose()
}
function Suyos { @(Get-Process Fluira -ErrorAction SilentlyContinue | Sort-Object StartTime) }
# Uno es Fluira y el otro su guardián, y los dos tienen que ser los mismos hasta el final.
function Abre($ajustes) {
    Suyos | Stop-Process -Force; Start-Sleep 2
    $ajustes | Set-Content "$suyo\ajustes.json"
    Start-Process $Fluira; Start-Sleep 11
    $script:yo = (Suyos)[0].Id
}
function Sigue($texto) { $p = Get-Process -Id $script:yo -ErrorAction SilentlyContinue; Mira ($p -and $p.Threads.Count -gt 0) "$texto; $([int]($p.WorkingSet64 / 1MB)) MB, $($p.HandleCount) manejadores" }

# Con el cristal que mira detrás, Windows deja sus ventanas fuera de las fotos: aquí va sin él.
Abre '{"seen":true,"welcomed":true,"live":false,"tongue":"Spanish"}'
$v = [Vigia]::Window('Fluira5Ventana')
"ventana: $v"
Mira ($v[2] -gt 1300) 'la ventana se abre a su tamaño'
$x = $v[0] + 34; $y = $v[1] + 34
$paginas = 6, 5, 7, 5, 5, 6, 5, 3, 2
for ($g = 0; $g -lt 9; $g++) {
    [Vigia]::Click($x + 107, $y + 103 + 45 * $g)
    for ($p = 0; $p -lt $paginas[$g]; $p++) { [Vigia]::Click($x + 60 + 247 + 124 * $p, $y + 98); Start-Sleep -Milliseconds 250; Foto "v-$g-$p" }
}
Sigue 'ha enseñado todas las páginas'
[System.Windows.Forms.SendKeys]::SendWait('%{F4}'); Start-Sleep 1
for ($i = 0; $i -lt 14; $i++) {
    $px = 1920 / 2 - 7 * 46 + 46 * $i
    [Vigia]::Click($px, 1080 - 42); Start-Sleep -Milliseconds 700; Foto "b-$i"
    [System.Windows.Forms.SendKeys]::SendWait('{ESC}'); Start-Sleep -Milliseconds 500
}
[Vigia]::Click(960, 28); Start-Sleep 1; Foto 'isla'
Sigue 'ha abierto lo que hay en la barra y la isla'

# Todo puesto a la vez.
$clases = 'Weather','Hours','Days','Sun','Moon','Clock','Calendar','Month','Next','Tasks','Notes','Timer','Stopwatch','Countdown','Water','Computer','Memory','Heat','Disk','Net','Batteries','Energy','Music','Volume','Switches','Clipboard','Shortcuts','Photo','Game','Minds','Call'
$n = 0
@{ all = @($clases | ForEach-Object { $n++; @{ id = $n; kind = $_ } }); last = $n } | ConvertTo-Json -Depth 4 | Set-Content "$suyo\widgets.json"
Abre '{"seen":true,"welcomed":true,"live":false,"meters":{"on":true},"aim":{"on":true,"in_games":false},"pets":{"on":true},"snow":{"on":true},"trail":{"on":true},"scenery":{"on":true},"billboard":{"on":true},"toasts":{"on":true},"notices":true,"seconds":true}'
Start-Sleep 5; Foto 'todo'
$antes = (Get-Process -Id $script:yo).TotalProcessorTime; Start-Sleep 5
"con todo puesto gasta $([int](((Get-Process -Id $script:yo).TotalProcessorTime - $antes).TotalMilliseconds / 50)) % de un núcleo, dibujando sin tarjeta gráfica"
foreach ($t in @(1280, 720), @(1920, 1080)) { try { Set-DisplayResolution -Width $t[0] -Height $t[1] -Force | Out-Null } catch {}; Start-Sleep 4; Foto "todo-$($t[0])" }
Sigue 'aguanta con todo puesto y al cambiar la resolución'
'--- registro'; Get-Content "$suyo\registro.txt" -Encoding UTF8
Suyos | Stop-Process -Force
if ($script:fallos) { exit 1 }
