# Lo que se ve al abrir Fluira, foto a foto, y cómo quedan las carpetas del Explorador con cada fondo.
#     ./explorador.ps1 -Fluira Fluira.exe
param([string] $Fluira = './Fluira.exe')
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -TypeDefinition (Get-Content vigia.cs -Raw)
[Vigia]::SetProcessDPIAware() | Out-Null
$salida = "$PWD\salida"; $suyo = "$env:LOCALAPPDATA\Fluira 5"
New-Item -ItemType Directory -Force $salida, $suyo | Out-Null
Add-Type -TypeDefinition (Get-Content fondo.cs -Raw) -ReferencedAssemblies System.Windows.Forms, System.Drawing -OutputAssembly "$PWD\Fondo.exe" -OutputType WindowsApplication -IgnoreWarnings
try { Set-DisplayResolution -Width 1920 -Height 1080 -Force | Out-Null } catch {}
function Foto($n) { $z = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds; $f = New-Object System.Drawing.Bitmap $z.Width, $z.Height; $g = [System.Drawing.Graphics]::FromImage($f); $g.CopyFromScreen($z.Location, [System.Drawing.Point]::Empty, $z.Size); $f.Save("$salida\$n.jpg", [System.Drawing.Imaging.ImageFormat]::Jpeg); $g.Dispose(); $f.Dispose() }
$t = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'
function Tono($claro) { Set-ItemProperty $t AppsUseLightTheme $claro; Set-ItemProperty $t SystemUsesLightTheme $claro; Set-ItemProperty $t EnableTransparency 1 }
# El borde de color de Windows, que mucha gente lleva puesto.
Set-ItemProperty 'HKCU:\Software\Microsoft\Windows\DWM' ColorPrevalence 1
Tono 0
Start-Process ./Fondo.exe quieto; Start-Sleep 3
function Abre($ajustes) {
    Get-Process Fluira -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 1
    $ajustes | Set-Content "$suyo\ajustes.json"; Start-Process $Fluira
}
Abre '{"seen":true,"welcomed":true,"live":false,"tongue":"Spanish","comets":"None"}'
$reloj = [Diagnostics.Stopwatch]::StartNew(); $n = 0
while ($reloj.ElapsedMilliseconds -lt 9000) { if ([Vigia]::Window('Fluira5Ventana')[2] -gt 0) { Foto ('abre-{0:00}' -f $n); $n++; if ($n -gt 24) { break } } else { Start-Sleep -Milliseconds 15 } }
Start-Sleep 2; Foto 'abierta'
$shell = New-Object -ComObject Shell.Application
foreach ($claro in 0, 1) {
    Tono $claro
    foreach ($b in 'Clear', 'Soft', 'Light') {
        if ($claro -and $b -eq 'Light') { continue }
        Abre ('{"seen":true,"welcomed":true,"live":false,"bar":false,"island":false,"tongue":"Spanish","outside":{"folders":{"on":true,"look":{"back":"' + $b + '","tint":0.1}}}}')
        Start-Sleep 7
        $v = [Vigia]::Window('Fluira5Ventana')
        if ($v[2] -gt 0) { [System.Windows.Forms.SendKeys]::SendWait('%{F4}') }
        @($shell.Windows()) | ForEach-Object { try { $_.Quit() } catch {} }; Start-Sleep 1
        Start-Process explorer.exe; Start-Sleep 5; Foto "e$claro-$b-inicio"
        @($shell.Windows()) | ForEach-Object { try { $_.Quit() } catch {} }; Start-Sleep 1
        Start-Process explorer.exe 'C:\Windows'; Start-Sleep 5; Foto "e$claro-$b-carpeta"
    }
}
'--- registro'; Get-Content "$suyo\registro.txt" -Encoding UTF8 | Select-Object -Last 15
Get-Process Fluira | Stop-Process -Force
