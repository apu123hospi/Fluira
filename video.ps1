# El widget de un GIF o un vídeo: se mueve, se para con un clic y con una ventana encima, y lo roto lo dice.
param([string] $Fluira = './Vieja.exe')
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -TypeDefinition (Get-Content "$PSScriptRoot/vigia.cs" -Raw)
[Vigia]::SetProcessDPIAware() | Out-Null
New-Item -ItemType Directory -Force salida | Out-Null
try { Set-DisplayResolution -Width 1920 -Height 1080 -Force | Out-Null } catch {}
$suyo = "$env:LOCALAPPDATA\Fluira 5"; New-Item -ItemType Directory -Force $suyo | Out-Null
function Foto($nombre) {
    $z = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds; $f = New-Object System.Drawing.Bitmap $z.Width, $z.Height
    $g = [System.Drawing.Graphics]::FromImage($f); $g.CopyFromScreen($z.Location, [System.Drawing.Point]::Empty, $z.Size); $g.Dispose()
    if ($nombre) { $f.Save("$PWD\salida\$nombre.png") }; $f
}
# Cuántos puntos de un trozo cambian entre dos momentos.
function Cambia($a, $b, $x, $y, $w, $h) { $n = 0; for ($j = $y; $j -lt $y + $h; $j += 6) { for ($i = $x; $i -lt $x + $w; $i += 6) { if ($a.GetPixel($i, $j) -ne $b.GetPixel($i, $j)) { $n++ } } }; $n }
$mal = 0
function Dice($bien, $que) { if ($bien) { "OK: $que" } else { $script:mal++; "FALLO: $que" } }
function Mueve { $a = Foto ''; Start-Sleep -Milliseconds 700; $b = Foto ''; $r = @((Cambia $a $b 130 130 260 260), (Cambia $a $b 530 130 120 120)); $a.Dispose(); $b.Dispose(); $r }
'{"seen":true,"welcomed":true,"live":false,"tongue":"Spanish","island":false}' | Set-Content "$suyo\ajustes.json"
$todos = @{ all = @(
    @{ id = 1; kind = 'Film'; size = 'Large'; at = @(100, 100); photo = "$PWD\clip #1 ñ.mp4" }, @{ id = 2; kind = 'Film'; size = 'Small'; at = @(500, 100); photo = "$PWD\prueba.gif" },
    @{ id = 3; kind = 'Film'; size = 'Small'; at = @(700, 100); photo = "$PWD\roto.mp4" }, @{ id = 4; kind = 'Film'; size = 'Wide'; at = @(500, 300); photo = "$PWD\clip #1 ñ.mp4"; whole = $true; loud = 0.5 },
    @{ id = 5; kind = 'Film'; size = 'Small'; at = @(900, 100) }, @{ id = 6; kind = 'Film'; size = 'Small'; at = @(900, 300); bare = $true; still = $true; photo = "$PWD\prueba.gif" }); last = 6; shown = $true }
$con = $env:CON
if ($con -eq 'nada') { $todos.all = @() } elseif ($con -eq 'gif') { $todos.all = @($todos.all[1]) } elseif ($con -eq 'video') { $todos.all = @($todos.all[0]) }
if ($con -eq 'fondo') {
    $todos.all += @{ id = 7; kind = 'Notes'; size = 'Wide'; at = @(100, 500); text = 'Una nota' }; $todos.all += @{ id = 8; kind = 'Clock'; size = 'Small'; at = @(500, 500) }; $todos.last = 8
    '{"seen":true,"welcomed":true,"live":false,"tongue":"Spanish","island":false,"scenery":{"on":true}}' | Set-Content "$suyo\ajustes.json"
}
[IO.File]::WriteAllText("$suyo\widgets.json", ($todos | ConvertTo-Json -Depth 5))
(New-Object -ComObject Shell.Application).MinimizeAll()
$fallos = { '--- registro'; Get-Content "$suyo\registro.txt" -Encoding UTF8 -ErrorAction SilentlyContinue; Get-Process *Vieja*, *Fluira* -ErrorAction SilentlyContinue | Format-Table Id, StartTime, CPU; Get-WinEvent -FilterHashtable @{ LogName = 'Application'; Level = 2; StartTime = (Get-Date).AddMinutes(-3) } -ErrorAction SilentlyContinue | Select-Object -First 4 | ForEach-Object { $_.Message } }
$p = Start-Process $Fluira -PassThru; Start-Sleep 20
if (-not (Get-Process -Id $p.Id -ErrorAction SilentlyContinue)) { 'FALLO: se ha cerrado'; (Foto 'cerrada').Dispose(); & $fallos; exit 1 }
[System.Windows.Forms.Cursor]::Position = '1610,148'; Start-Sleep 2; [Vigia]::Click(1610, 148); Start-Sleep 4
(Foto 'antes').Dispose()
$m = Mueve; Dice ($m[0] -gt 50) "el vídeo se mueve ($($m[0]))"; Dice ($m[1] -gt 5) "el GIF se mueve ($($m[1]))"
$c = (Get-Process -Id $p.Id).CPU; Start-Sleep 10; $p.Refresh(); "procesador: {0:n1} % de un núcleo, {1:n0} MB" -f (((Get-Process -Id $p.Id).CPU - $c) * 10), ($p.WorkingSet64 / 1MB)
if ($con -eq 'fondo') { $v = Foto ''; foreach ($i in 1..22) { Start-Sleep -Milliseconds 600; $n = Foto ''; "OK: $i  vídeo $(Cambia $v $n 130 130 260 260)  gif $(Cambia $v $n 530 130 120 120)  nota $(Cambia $v $n 110 510 300 130)  fondo $(Cambia $v $n 1000 600 500 300)  seg $((Get-Date).Second)"; $v.Dispose(); $v = $n } }
if ($con -ne 'todo') { (Foto 'final').Dispose(); & $fallos; exit 0 }
function Pulsa($x, $y) { [System.Windows.Forms.Cursor]::Position = New-Object System.Drawing.Point $x, $y; Start-Sleep 2; [Vigia]::Click($x, $y); Start-Sleep 3 }
Pulsa 260 260; $m = Mueve; Dice ($m[0] -eq 0) "con un clic se para ($($m[0]))"; (Foto 'parado').Dispose()
Pulsa 260 260; $m = Mueve; Dice ($m[0] -gt 50) "con otro sigue ($($m[0]))"
# Con una ventana encima de todos.
$v = New-Object System.Windows.Forms.Form; $v.StartPosition = 'Manual'; $v.Location = '40,40'; $v.Size = '1300,800'; $v.TopMost = $true; $v.Show(); [System.Windows.Forms.Application]::DoEvents(); Start-Sleep 4
$c = (Get-Process -Id $p.Id).CPU; Start-Sleep 10; "tapados: {0:n1} % de un núcleo" -f (((Get-Process -Id $p.Id).CPU - $c) * 10)
$v.Close(); [System.Windows.Forms.Application]::DoEvents(); Start-Sleep 5; $m = Mueve; Dice ($m[0] -gt 50) "al quitarla, sigue ($($m[0]))"
(Foto 'despues').Dispose()
Dice (-not (Get-Process -Id $p.Id).HasExited) 'sigue abierta'
& $fallos
exit $mal
