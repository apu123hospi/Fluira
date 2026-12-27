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

# El idioma: sin haber elegido, el de Windows, que aquí está en inglés. Al elegir otro en Aspecto, la aplicación se cierra y se abre ella sola.
$settings = "$env:LOCALAPPDATA\Fluira\ajustes.json"; $data = "$env:LOCALAPPDATA\Fluira"; New-Item -ItemType Directory -Force $data | Out-Null; '{"Enabled":true}' | Set-Content "$data\musica.json"
Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes
$app = Start-Process $Exe -ArgumentList '--pagina', 'Look' -PassThru
Wait-For 'en un Windows en inglés sale en inglés' { [Ventana]::Visible("Fluira $([char]0xB7) Music") }
Wait-For 'la página de Aspecto se abre' { [Ventana]::ConfiguradorVisible() }
Start-Sleep 8
$window = [System.Windows.Automation.AutomationElement]::FromHandle([Ventana]::Configurador())
function Find-Named($name) { $c = New-Object System.Windows.Automation.PropertyCondition ([System.Windows.Automation.AutomationElement]::NameProperty, $name); foreach ($v in 1..15) { $e = $window.FindAll([System.Windows.Automation.TreeScope]::Descendants, $c) | Where-Object { $_.Current.ControlType.ProgrammaticName -like '*RadioButton' } | Select-Object -First 1; if ($e) { return $e }; Start-Sleep 1 } }
$tab = Find-Named 'Language'
Check ($null -ne $tab) 'la pestaña del idioma esta'
$tab.GetCurrentPattern([System.Windows.Automation.SelectionItemPattern]::Pattern).Select()
Start-Sleep 2
$named = New-Object System.Windows.Automation.PropertyCondition ([System.Windows.Automation.AutomationElement]::NameProperty, "$([char]0x65E5)$([char]0x672C)$([char]0x8A9E)")
$choice = Find-Named "$([char]0x65E5)$([char]0x672C)$([char]0x8A9E)"
Check ($null -ne $choice) 'se puede elegir el idioma'
$choice.GetCurrentPattern([System.Windows.Automation.SelectionItemPattern]::Pattern).Select()
Wait-For 'al cambiar de idioma se cierra' { $app.HasExited }
Wait-For 'y se vuelve a abrir en el otro' { [Ventana]::Visible("Fluira $([char]0xB7) $([char]0x97F3)$([char]0x697D)") }
Wait-For 'con la ventana delante' { [Ventana]::ConfiguradorVisible() }
Check (@(Get-Process Fluira).Count -eq 1) 'y solo queda una copia abierta'
Check (-not (Test-Path $log)) 'cambiar de idioma no registra errores'
Get-Process Fluira | Stop-Process
Remove-Item "$data\musica.json"

