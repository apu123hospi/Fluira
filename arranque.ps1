# Arranca la aplicación compilada y comprueba su comportamiento básico desde fuera.
param([Parameter(Mandatory)] [string] $Exe, [string] $Capturas, [string] $Nueva)
$ErrorActionPreference = 'Stop'

Add-Type @'
using System;
using System.Runtime.InteropServices;
public static class Ventana {
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern IntPtr FindWindow(string clase, string titulo);
    [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr ventana);
    [DllImport("user32.dll")] static extern bool GetWindowRect(IntPtr ventana, out Rectangulo zona);
    struct Rectangulo { public int Izquierda, Arriba, Derecha, Abajo; }
    public static int[] Zona() {
        Rectangulo r;
        GetWindowRect(FindWindow(null, "Fluira"), out r);
        return new[] { r.Izquierda, r.Arriba, r.Derecha - r.Izquierda, r.Abajo - r.Arriba };
    }
    public static IntPtr Configurador() { return FindWindow(null, "Fluira"); }
    public static bool Visible(string titulo) { return IsWindowVisible(FindWindow(null, titulo)); }
    public static bool OverlayVisible() { return IsWindowVisible(FindWindow(null, "Fluira \u00B7 Overlay")); }
    public static bool ConfiguradorVisible() { return IsWindowVisible(FindWindow(null, "Fluira")); }
}
'@

$log = "$env:LOCALAPPDATA\Fluira\error.log"
function Check($condition, $message) {
    if ($condition) { "OK: $message"; return }
    if (Test-Path $log) { Get-Content $log }
    throw "FALLO: $message"
}

# La primera vez que arranca un programa, estas máquinas pueden tardar más de lo normal.
function Wait-For($message, [scriptblock] $condition) {
    $clock = [Diagnostics.Stopwatch]::StartNew()
    while (-not (& $condition) -and $clock.Elapsed.TotalSeconds -lt 60) { Start-Sleep -Milliseconds 100 }
    Check (& $condition) ("$message ({0:N1} s)" -f $clock.Elapsed.TotalSeconds)
}

function Measure-App($process, $label) {
    $process.Refresh()
    $before = $process.TotalProcessorTime.TotalSeconds
    Start-Sleep 8
    $process.Refresh()
    "${label}: {0:N1} % de un núcleo, {1:N0} MB" -f (($process.TotalProcessorTime.TotalSeconds - $before) * 100 / 8), ($process.WorkingSet64 / 1MB)
}

# El .exe solo, en otra carpeta, como lo tendrá el usuario. Y con los datos de cuando la aplicación se llamaba WiFi App.
$solo = New-Item -ItemType Directory -Force "$env:TEMP\una carpeta"
Copy-Item $Exe $solo
$Exe = "$solo\Fluira.exe"
$run = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
New-Item -ItemType Directory -Force "$env:LOCALAPPDATA\WifiApp" | Out-Null
'{"Accent":4,"Style":0,"Theme":2,"Transparency":0.6}' | Set-Content "$env:LOCALAPPDATA\WifiApp\ajustes.json"
if (-not (Test-Path $run)) { New-Item $run | Out-Null } # Un usuario recién creado no la tiene.
New-ItemProperty $run WifiApp -Value 'C:\WifiApp.exe --segundo-plano' -Force | Out-Null

$app = Start-Process $Exe -ArgumentList '--segundo-plano' -PassThru
Wait-For 'trae los ajustes de la versión antigua' { Test-Path "$env:LOCALAPPDATA\Fluira\ajustes.json" }
Wait-For 'no deja la carpeta antigua' { -not (Test-Path "$env:LOCALAPPDATA\WifiApp") }
Wait-For 'la versión antigua ya no arranca con Windows' { -not (Get-ItemProperty $run).WifiApp }
Wait-For 'la nueva arranca en su lugar' { schtasks /Query /TN Fluira 2>$null | Out-Null; $LASTEXITCODE -eq 0 }
Start-Sleep 8
Check (-not $app.HasExited) 'sigue en marcha a los 8 segundos'
schtasks /Delete /TN Fluira /F | Out-Null
Check (-not [Ventana]::ConfiguradorVisible()) 'en segundo plano no abre la ventana'

$second = Start-Process $Exe -PassThru
Check ($second.WaitForExit(8000)) 'la segunda copia se cierra sola'
Start-Sleep 2
$app.Refresh()
Check (-not $app.HasExited) 'la primera copia sigue en marcha'
Check ([Ventana]::ConfiguradorVisible()) 'abrirla otra vez muestra la ventana'

Measure-App $app 'Con la ventana abierta'
Check (-not (Test-Path $log)) 'no hay errores registrados'
Stop-Process $app

# Otra vez, ahora con el cristal y una ventana de color detrás: tiene que verse a través, y seguir sus cambios.
$settings = "$env:LOCALAPPDATA\Fluira\ajustes.json"
New-Item -ItemType Directory -Force (Split-Path $settings) | Out-Null
'{"Accent":0,"Style":1,"Theme":2,"Transparency":0.9}' | Set-Content $settings
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
$behind = New-Object System.Windows.Forms.Form -Property @{ FormBorderStyle = 'None'; WindowState = 'Maximized'; BackColor = 'Firebrick'; ShowInTaskbar = $false }
$behind.Show()
[System.Windows.Forms.Application]::DoEvents()

$app = Start-Process $Exe -PassThru
Start-Sleep 8
$app.Refresh()
Check (-not $app.HasExited) 'arranca con el estilo cristal'
Check ([Ventana]::ConfiguradorVisible()) 'la ventana de cristal se abre'

function Get-GlassColor($name) {
    $x, $y, $width, $height = [Ventana]::Zona()
    $image = New-Object System.Drawing.Bitmap $width, $height
    $g = [System.Drawing.Graphics]::FromImage($image)
    $g.CopyFromScreen($x, $y, 0, 0, $image.Size)
    if ($Capturas) { $image.Save("$Capturas\$name.png") }
    $pixel = $image.GetPixel([int]($width * 0.6), $height - 12) # Una zona sin texto.
    "Cristal sobre $($behind.BackColor.Name): $pixel" | Out-Host
    $pixel
}
$red = Get-GlassColor 'pantalla-cristal-1'
$behind.BackColor = 'RoyalBlue'
$behind.Refresh()
[System.Windows.Forms.Application]::DoEvents()
Start-Sleep 5
$blue = Get-GlassColor 'pantalla-cristal-2'
Check ($red.R -gt $red.B + 20) 'el cristal deja ver el fondo'
Check ($blue.B -gt $blue.R + 20) 'el cristal sigue los cambios del fondo'

$other = New-Object System.Windows.Forms.Form -Property @{ Width = 200; Height = 100; StartPosition = 'Manual'; Location = '0,0'; TopMost = $true }
$other.Show()
$other.Activate()
[System.Windows.Forms.Application]::DoEvents()
Start-Sleep 2
$inactive = Get-GlassColor 'pantalla-cristal-3'
$other.Close()
Check ($inactive.B -gt $inactive.R + 20) 'el cristal sigue al usar otra ventana'

Measure-App $app 'Con el cristal quieto'
Check (-not (Test-Path $log)) 'el cristal no registra errores'
Stop-Process $app
$behind.Close()
Remove-Item $settings

# Por último, leyendo el equipo sin parar: la página de rendimiento abierta y el overlay encendido.
$overlay = "$env:LOCALAPPDATA\Fluira\overlay.json"
'{"Enabled":true,"Anchor":2,"Layout":0,"Scale":1.2,"Background":0.7,"Clarity":1,"Margin":16,"Color":"#7CFFB2","OnlyInGames":false,"ShowTitles":true,"Hotkey":true,"Metrics":[0,3,4,5,7,8,9,14,15,16,17,18,19,20,21]}' | Set-Content $overlay
$app = Start-Process $Exe -ArgumentList '--segundo-plano', '--pagina', 'Performance' -PassThru
Start-Sleep 10
$app.Refresh()
Check (-not $app.HasExited) 'arranca con el overlay encendido'
Check ([Ventana]::OverlayVisible()) 'el overlay se ve'
Measure-App $app 'Solo con el overlay'
(Start-Process $Exe -PassThru).WaitForExit(8000) | Out-Null
Start-Sleep 3
Measure-App $app 'Con el overlay y las gráficas'
if ($Capturas) {
    $screen = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
    $image = New-Object System.Drawing.Bitmap $screen.Width, $screen.Height
    [System.Drawing.Graphics]::FromImage($image).CopyFromScreen(0, 0, 0, 0, $image.Size)
    $image.Save("$Capturas\pantalla-rendimiento.png")
}
Check (-not (Test-Path $log)) 'medir el equipo no registra errores'
Stop-Process $app
Remove-Item $overlay

# Y con todo lo que va fuera de la ventana encendido.
$data = "$env:LOCALAPPDATA\Fluira"
'{"Enabled":true,"OnlyInGames":false}' | Set-Content "$data\crosshair.json"
'{"Enabled":true}' | Set-Content "$data\musica.json"
'{"Language":1}' | Set-Content $settings
$app = Start-Process $Exe -ArgumentList '--segundo-plano' -PassThru
Start-Sleep 8
$app.Refresh()
Check (-not $app.HasExited) 'arranca con el crosshair y el widget'
Check ([Ventana]::Visible("Fluira $([char]0xB7) Crosshair")) 'el crosshair se ve'
Check ([Ventana]::Visible("Fluira $([char]0xB7) M$([char]0xFA)sica")) 'el widget se ve'
Measure-App $app 'Con el crosshair, el widget y los avisos'
Check (-not (Test-Path $log)) 'lo que va fuera de la ventana no registra errores'
Stop-Process $app
Remove-Item "$data\crosshair.json"

# El idioma: sin haber elegido, el de Windows, que aquí está en inglés. Al elegir otro en Aspecto, la aplicación se cierra y se abre ella sola.
Remove-Item $settings
Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes
$app = Start-Process $Exe -ArgumentList '--pagina', 'Look' -PassThru
Wait-For 'en un Windows en inglés sale en inglés' { [Ventana]::Visible("Fluira $([char]0xB7) Music") }
Wait-For 'la página de Aspecto se abre' { [Ventana]::ConfiguradorVisible() }
Start-Sleep 3
$window = [System.Windows.Automation.AutomationElement]::FromHandle([Ventana]::Configurador())
$named = New-Object System.Windows.Automation.PropertyCondition ([System.Windows.Automation.AutomationElement]::NameProperty, "Espa$([char]0xF1)ol")
$choice = $window.FindFirst([System.Windows.Automation.TreeScope]::Descendants, $named)
Check ($null -ne $choice) 'se puede elegir el idioma'
$choice.GetCurrentPattern([System.Windows.Automation.SelectionItemPattern]::Pattern).Select()
Wait-For 'al cambiar de idioma se cierra' { $app.HasExited }
Wait-For 'y se vuelve a abrir en el otro' { [Ventana]::Visible("Fluira $([char]0xB7) M$([char]0xFA)sica") }
Wait-For 'con la ventana delante' { [Ventana]::ConfiguradorVisible() }
Check (@(Get-Process Fluira).Count -eq 1) 'y solo queda una copia abierta'
Check (-not (Test-Path $log)) 'cambiar de idioma no registra errores'
Get-Process Fluira | Stop-Process
Remove-Item "$data\musica.json", $settings

# La memoria: primero vigilando en segundo plano, y luego con su página delante.
'{"OnThreshold":true,"Threshold":95}' | Set-Content "$data\memoria.json"
$app = Start-Process $Exe -ArgumentList '--segundo-plano', '--pagina', 'Memory' -PassThru
Start-Sleep 6
Measure-App $app 'Vigilando la memoria'
(Start-Process $Exe -PassThru).WaitForExit(8000) | Out-Null
Start-Sleep 3
Measure-App $app 'Con la página de memoria'
Check (-not $app.HasExited) 'la página de memoria se abre'
Check (-not (Test-Path $log)) 'vigilar la memoria no registra errores'
Stop-Process $app
Remove-Item "$data\memoria.json"

# Actualizarse sola: con otra versión publicada en un servidor de este mismo equipo.
if ($Nueva) {
    $web = New-Item -ItemType Directory -Force "$env:TEMP\publicado"
    Copy-Item $Nueva "$web\Fluira.exe"
    function Publish($version, $sha, $minimum) {
        @{ version = $version; minimum = $minimum; file = 'Fluira.exe'; size = (Get-Item "$web\Fluira.exe").Length; sha256 = $sha; notes = @('Una mejora') } | ConvertTo-Json | Set-Content "$web\version.json"
    }
    Publish '3.13.1' (Get-FileHash "$web\Fluira.exe" -Algorithm SHA256).Hash
    $server = Start-Process python -ArgumentList '-m', 'http.server', '8123', '--bind', '127.0.0.1', '--directory', "`"$web`"" -PassThru -WindowStyle Hidden -RedirectStandardError "$env:TEMP\servidor.log"
    # La aplicación pregunta a los dos segundos, y si nadie contesta no vuelve a hacerlo hasta media hora después.
    Wait-For 'el servidor de prueba contesta' { try { (Invoke-WebRequest 'http://127.0.0.1:8123/version.json' -TimeoutSec 5).StatusCode -eq 200 } catch { $false } }
    $from = '--segundo-plano', '--actualizar-desde', 'http://127.0.0.1:8123/version.json'

    # Cuando esta versión deja de valer se cierra todo lo suyo, y solo queda su ventana para poner la nueva. También al volver a abrirla sin internet.
    $good = (Get-FileHash "$web\Fluira.exe" -Algorithm SHA256).Hash
    '{"Enabled":true}' | Set-Content "$data\musica.json"
    $app = Start-Process $Exe -PassThru -ArgumentList $from
    $widget = "Fluira $([char]0xB7) Music"
    Wait-For 'mientras vale, el widget se ve' { [Ventana]::Visible($widget) }
    Start-Sleep 5
    $app.Refresh()
    Check (-not $app.HasExited -and -not [Ventana]::ConfiguradorVisible()) 'y sin una versión mínima no pasa nada'
    Stop-Process $app
    $app.WaitForExit()
    Publish '3.13.1' $good '3.13.1'
    $app = Start-Process $Exe -PassThru -ArgumentList $from
    Wait-For 'cuando deja de valer se cierra' { $app.HasExited }
    Wait-For 'y se abre su ventana' { [Ventana]::ConfiguradorVisible() }
    Start-Sleep 4
    Check (-not [Ventana]::Visible($widget)) 'ya sin el widget'
    Check (@(Get-Process Fluira).Count -eq 1) 'y se queda quieta: una sola copia'
    Check ((Get-Item $Exe).VersionInfo.FileVersion -ne '3.13.1.0') 'sin instalar nada que no se haya pedido'
    Get-Process Fluira | Stop-Process
    Start-Sleep 2
    $app = Start-Process $Exe -PassThru -ArgumentList '--segundo-plano', '--actualizar-desde', 'http://127.0.0.1:8124/version.json'
    Wait-For 'sin internet también sale solo su ventana' { [Ventana]::ConfiguradorVisible() }
    Start-Sleep 3
    Check (-not [Ventana]::Visible($widget)) 'y sigue sin el widget'
    Check (-not (Test-Path $log)) 'dejar de valer no registra errores'
    Stop-Process $app
    $app.WaitForExit()
    Remove-Item "$data\musica.json", "$data\actualizaciones.json"
    Publish '3.13.1' $good
    '{"Mode":1}' | Set-Content "$data\actualizaciones.json"
    $settingsBefore = (Get-ChildItem $data -File | ForEach-Object Name) -join ' '

    $app = Start-Process $Exe -ArgumentList $from -PassThru
    try { Wait-For 'la versión nueva ocupa el sitio de la anterior' { (Get-Item $Exe -ErrorAction Ignore).VersionInfo.FileVersion -eq '3.13.1.0' } }
    catch {
        Get-Content "$env:TEMP\servidor.log" # Hasta dónde ha llegado: si ha preguntado, y si lo ha descargado.
        Get-ChildItem $solo | ForEach-Object { "$($_.Name) $($_.Length)" }
        throw
    }
    Wait-For 'la anterior se cierra' { $app.HasExited }
    Wait-For 'la nueva se abre sola' { Get-Process Fluira -ErrorAction Ignore }
    Wait-For 'no deja restos en la carpeta' { (Get-ChildItem $solo).Count -eq 1 }
    $app = Get-Process Fluira
    Check ($app.Path -eq $Exe) 'se abre desde su sitio de siempre'
    Check (-not [Ventana]::ConfiguradorVisible()) 'si se actualiza sola no abre la ventana'
    Check (((Get-ChildItem $data -File | ForEach-Object Name) -join ' ') -eq $settingsBefore) 'los ajustes siguen ahí'
    Check (-not (Test-Path $log)) 'actualizarse no registra errores'
    Stop-Process $app
    $app.WaitForExit()

    # Una descarga estropeada no cambia nada.
    Publish '3.13.2' ('0' * 64)
    $app = Start-Process $Exe -ArgumentList $from -PassThru
    Start-Sleep 12
    $app.Refresh()
    Check (-not $app.HasExited) 'con una descarga estropeada sigue en marcha'
    Check ((Get-Item $Exe).VersionInfo.FileVersion -eq '3.13.1.0') 'y se queda la versión que había'
    Check (-not (Test-Path $log)) 'una descarga estropeada no registra errores'
    Stop-Process $app
    Stop-Process $server
}
