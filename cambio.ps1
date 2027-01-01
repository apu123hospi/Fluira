# Cambia la resolución con Fluira abierta y dice lo que tarda en recolocarse, con poco puesto y con casi todo.
#     ./cambio.ps1 -Fluira Fluira.exe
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

foreach ($caso in @('poco', ''), @('todo', ',"meters":{"on":true},"pets":{"on":true},"snow":{"on":true},"scenery":{"on":true}')) {
    Abre ('{"seen":true,"welcomed":true,"live":false' + $caso[1] + '}')
    foreach ($t in @(1280, 720), @(1920, 1080)) {
        Set-DisplayResolution -Width $t[0] -Height $t[1] -Force | Out-Null
        $reloj = [Diagnostics.Stopwatch]::StartNew(); $antes = ''
        while ($reloj.ElapsedMilliseconds -lt $(if ($caso[0] -eq 'todo') { 22000 } else { 9000 })) {
            $v = [Vigia]::Window('Fluira5Ventana') -join ' '
            if ($v -ne $antes) { "$($caso[0]) a $($t[0]): $($reloj.ElapsedMilliseconds) ms, ventana $v"; $antes = $v }
            Start-Sleep -Milliseconds 30
        }
        Foto "$($caso[0])-$($t[0])"
        Mira ($v -match $(if ($t[0] -eq 1920) { ' 1448 928$' } else { ' 1320 ' })) "$($caso[0]) a $($t[0]): acaba a su tamaño"
        Mira (-not ($v -match '^0 0 ')) "$($caso[0]) a $($t[0]): y en su sitio"
    }
}
'--- registro'; Get-Content "$suyo\registro.txt" -Encoding UTF8
if ($script:fallos) { exit 1 }
