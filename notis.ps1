# Las notificaciones que enseña Fluira llevan el icono de quien las manda: un programa, y el propio Windows.
#     ./notis.ps1 -Fluira Fluira.exe
param([string] $Fluira = './Fluira.exe')
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -TypeDefinition (Get-Content vigia.cs -Raw)
[Vigia]::SetProcessDPIAware() | Out-Null
$salida = "$PWD\salida"; $suyo = "$env:LOCALAPPDATA\Fluira 5"
New-Item -ItemType Directory -Force $salida, $suyo | Out-Null
try { Set-DisplayResolution -Width 1920 -Height 1080 -Force | Out-Null } catch {}
# El permiso para leerlas, que en casa da la persona.
foreach ($r in 'HKCU:', 'HKLM:') { foreach ($k in '', '\NonPackaged') {
    $c = "$r\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\userNotificationListener$k"
    New-Item -Force $c | Out-Null; Set-ItemProperty $c Value Allow } }
[Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime] | Out-Null
[Windows.Data.Xml.Dom.XmlDocument, Windows.Data.Xml.Dom.XmlDocument, ContentType = WindowsRuntime] | Out-Null
function Manda($quien, $titulo) {
    $x = New-Object Windows.Data.Xml.Dom.XmlDocument
    $x.LoadXml("<toast><visual><binding template='ToastGeneric'><text>$titulo</text><text>Una notificación de prueba</text></binding></visual></toast>")
    [Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier($quien).Show((New-Object Windows.UI.Notifications.ToastNotification $x))
}
$env:FLUIRA_FOTO = '1'
'{"seen":true,"welcomed":true,"live":true,"direct":false,"tongue":"Spanish","comets":"None","island":false,"islet":{"bell":{"on":true}},"toasts":{"on":true,"tells":["Notice"]}}' | Set-Content "$suyo\ajustes.json"
Start-Process $Fluira; Start-Sleep 12
$n = 0
foreach ($q in @('{1AC14E77-02E7-4E5D-B744-2EB1AE5198B7}\WindowsPowerShell\v1.0\powershell.exe', 'MSEdge', 'Windows.SystemToast.SecurityAndMaintenance', 'Windows.SystemToast.AutoPlay')) {
    $n++; "$n $q"
    try { Manda $q "La $n" } catch { "FALLO: $_" }
    Start-Sleep 6
    $f = New-Object System.Drawing.Bitmap 700, 260; $g = [System.Drawing.Graphics]::FromImage($f); $g.CopyFromScreen(1220, 0, 0, 0, $f.Size); $f.Save("$salida\noti-$n.png"); $g.Dispose()
    Start-Sleep 7
}
Get-Content "$suyo\registro.txt" -Encoding UTF8 | Select-Object -Last 15
Get-Process Fluira | Stop-Process -Force
