# Arranca Fluira 5 en un Windows de verdad y mira desde fuera lo que hace. Deja capturas en -Capturas.
param([Parameter(Mandatory)] [string] $Exe, [string] $Capturas = 'capturas', [switch] $SoloMirar)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type @'
using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;
using System.Text;
public static class Fluira5 {
    delegate bool Cada(IntPtr v, IntPtr p);
    [DllImport("user32.dll")] static extern bool EnumWindows(Cada c, IntPtr p);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetClassName(IntPtr v, StringBuilder t, int n);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern IntPtr FindWindow(string clase, string titulo);
    [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr v);
    [DllImport("user32.dll")] static extern bool GetWindowRect(IntPtr v, out Zona z);
    [DllImport("user32.dll")] static extern bool SetProcessDPIAware();
    [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
    [DllImport("user32.dll")] static extern void mouse_event(uint q, int x, int y, int d, IntPtr e);
    [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr v, int c);
    struct Zona { public int I, S, D, B; }
    public static void Nitido() { SetProcessDPIAware(); }
    public static string[] Ventanas(string cual) {
        var todas = new List<string>();
        EnumWindows((v, p) => {
            var clase = new StringBuilder(80);
            GetClassName(v, clase, 80);
            if (clase.ToString() == cual) {
                Zona z; GetWindowRect(v, out z);
                todas.Add((IsWindowVisible(v) ? "visible" : "oculta") + " " + z.I + "," + z.S + " " + (z.D - z.I) + "x" + (z.B - z.S));
            }
            return true;
        }, IntPtr.Zero);
        return todas.ToArray();
    }
    public static bool BarraDeWindows() { return IsWindowVisible(FindWindow("Shell_TrayWnd", null)); }
    public static void Pulsar(uint abajo, uint arriba) { mouse_event(abajo, 0, 0, 0, IntPtr.Zero); System.Threading.Thread.Sleep(60); mouse_event(arriba, 0, 0, 0, IntPtr.Zero); }
    public static void Rueda(int d) { mouse_event(0x800, 0, 0, d, IntPtr.Zero); }
}
'@
[Fluira5]::Nitido()
New-Item -ItemType Directory -Force $Capturas | Out-Null
$zona = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
$registro = "$env:LOCALAPPDATA\Fluira 5\registro.txt"
$fallos = @()
function Mirar($bien, $texto) { if ($bien) { "OK: $texto" } else { "FALLO: $texto"; $script:fallos += $texto } }
function Foto($nombre) {
    $foto = New-Object System.Drawing.Bitmap $zona.Width, $zona.Height
    $lienzo = [System.Drawing.Graphics]::FromImage($foto)
    $lienzo.CopyFromScreen($zona.Location, [System.Drawing.Point]::Empty, $zona.Size)
    $foto.Save("$PWD\$Capturas\$nombre.png")
    $lienzo.Dispose(); $foto.Dispose()
}
# La ventana de los ajustes: dónde está, o nada si no se ve.
function Ventana { $v = @([Fluira5]::Ventanas('Fluira5Ventana') -like 'visible*')[0]; if ($v) { ,@([regex]::Matches($v, '-?\d+') | ForEach-Object { [int]$_.Value }) } }
function Pulsa($x, $y) { Raton $x $y; [Fluira5]::Pulsar(2, 4); Start-Sleep -Milliseconds 1200 }
# Sin tarjeta gráfica, estas máquinas tardan unos segundos en atender cada cosa.
function Espera([bool] $abierta) { foreach ($i in 1..40) { if (($null -ne (Ventana)) -eq $abierta) { return $true }; Start-Sleep -Milliseconds 250 }; $false }
function Raton($x, $y) { [Fluira5]::SetCursorPos($x, $y) | Out-Null; Start-Sleep -Milliseconds 700 }

"Pantalla: $($zona.Width)x$($zona.Height)"
# Así le pregunta la versión de antes si puede ponerla en su sitio.
Mirar ((Start-Process $Exe '--comprobar' -PassThru -Wait).ExitCode -eq 0) 'dice que puede funcionar en este equipo'
Remove-Item "$env:LOCALAPPDATA\Fluira 5" -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force "$env:LOCALAPPDATA\Fluira 5" | Out-Null
'{"seen":true}' | Set-Content "$env:LOCALAPPDATA\Fluira 5\ajustes.json" # Como si ya se hubiera contestado que la barra se ve.
$env:FLUIRA_FOTO = '1'
Raton ($zona.Width / 2) 300
$reloj = [Diagnostics.Stopwatch]::StartNew()
$app = Start-Process $Exe -PassThru
while (-not ([Fluira5]::Ventanas('Fluira5Cristal') -like 'visible*') -and $reloj.Elapsed.TotalSeconds -lt 25 -and -not $app.HasExited) { Start-Sleep -Milliseconds 50 }
"Primera ventana a la vista: {0:N1} s" -f $reloj.Elapsed.TotalSeconds
Start-Sleep 5
$ventanas = [Fluira5]::Ventanas('Fluira5Cristal')
$ventanas
Mirar (-not $app.HasExited) 'sigue abierta'
Mirar (@($ventanas -like 'visible*').Count -eq 3) 'la barra, la isla y el reloj están a la vista'
Mirar (-not [Fluira5]::BarraDeWindows()) 'la barra de Windows está escondida'
Foto '1-quieta'
$v = Ventana
Mirar ($null -ne $v) 'la ventana de los ajustes se abre sola'
if (-not $SoloMirar -and $v) {
    "La ventana: $($v -join ' ')"
    # Las páginas de la izquierda, una por una: a la vista y sin cerrarse.
    $alto = 135
    foreach ($pagina in 'escritorio', 'adornos', 'windows', 'juegos', 'discord', 'equipo', 'musica', 'ias', 'ajustes') {
        Pulsa ($v[0] + 156) ($v[1] + $alto); Foto "1-ventana-$pagina"; $alto += 44.6
        if ($app.HasExited) { Mirar $false "sigue abierta en la página de $pagina"; break }
    }
    $app.Refresh(); $antes = $app.TotalProcessorTime.TotalSeconds; Start-Sleep 5; $app.Refresh()
    "Con la ventana abierta y quieta: {0:N1} % de un núcleo, {1:N0} MB" -f (($app.TotalProcessorTime.TotalSeconds - $antes) * 100 / 5), ($app.PrivateMemorySize64 / 1MB)
    Pulsa ($v[0] + $v[2] - 74) ($v[1] + 72)
    Mirar (Espera $false) 'se cierra con su botón'
    Start-Process $Exe
    Mirar (Espera $true) 'al abrir Fluira otra vez, enseña su ventana'
    Foto '1-ventana-otra-vez'
    [System.Windows.Forms.SendKeys]::SendWait('%{F4}')
    Mirar (Espera $false) 'se cierra con Alt+F4'
    Mirar (-not $app.HasExited) 'y Fluira sigue'
}
if (-not $SoloMirar -and -not $app.HasExited) {
    Start-Process notepad; Start-Sleep 4
    $abajo = $zona.Height - 46; $medio = $zona.Width / 2
    Raton ($medio - 70) $abajo; Foto '2-ola'
    # El logo está en el extremo izquierdo de la barra: se busca de fuera hacia dentro.
    foreach ($x in ($medio - 330), ($medio - 300), ($medio - 270), ($medio - 240), ($medio - 210)) { Raton $x $abajo; Foto ("3-buscar-{0:N0}" -f $x) }
    [Fluira5]::Pulsar(8, 16); Start-Sleep 2; Foto '4-menu'
    Raton $medio 200; [Fluira5]::Pulsar(2, 4); Start-Sleep 1; Foto '5-cerrado'
    $app.Refresh(); $antes = $app.TotalProcessorTime.TotalSeconds; Start-Sleep 8; $app.Refresh()
    "Quieta: {0:N1} % de un núcleo, {1:N0} MB" -f (($app.TotalProcessorTime.TotalSeconds - $antes) * 100 / 8), ($app.PrivateMemorySize64 / 1MB)
}
"--- registro.txt"
if (Test-Path $registro) { Get-Content $registro -Encoding UTF8 }
"---"
# De golpe, como desde el Administrador de tareas: la barra de Windows tiene que volver sola.
if (-not $app.HasExited) { Stop-Process -Id $app.Id -Force }
$reloj.Restart()
while (-not [Fluira5]::BarraDeWindows() -and $reloj.Elapsed.TotalSeconds -lt 15) { Start-Sleep -Milliseconds 100 }
Mirar ([Fluira5]::BarraDeWindows()) ('la barra de Windows vuelve al cerrarla de golpe ({0:N1} s)' -f $reloj.Elapsed.TotalSeconds)
Start-Sleep 1; Foto '6-despues'
Get-Process Fluira*, notepad -ErrorAction SilentlyContinue | Stop-Process -Force
if ($fallos) { throw ($fallos -join '; ') }
