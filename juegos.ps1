# Abre un juego de mentira con Fluira puesta, de varias maneras, y dice si Fluira se le pone encima, le quita el foco o lo minimiza.
#     ./juegos.ps1 -Fluira Fluira.exe
param([string] $Fluira = 'Fluira.exe')
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -TypeDefinition (Get-Content vigia.cs -Raw)
[Vigia]::SetProcessDPIAware() | Out-Null
$salida = "$PWD\salida"; $casa = 'C:\Pruebas\Falso'
New-Item -ItemType Directory -Force $salida, $casa | Out-Null
Add-Type -TypeDefinition (Get-Content juego.cs -Raw) -ReferencedAssemblies System.Windows.Forms, System.Drawing -OutputAssembly "$casa\Juego.exe" -OutputType WindowsApplication -IgnoreWarnings
try { Set-DisplayResolution -Width 1920 -Height 1080 -Force } catch { "no se cambia la pantalla: $_" }
Start-Sleep 2
function Foto($nombre) {
    $z = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds; $f = New-Object System.Drawing.Bitmap $z.Width, $z.Height
    $g = [System.Drawing.Graphics]::FromImage($f); try { $g.CopyFromScreen($z.Location, [System.Drawing.Point]::Empty, $z.Size); $f.Save("$salida\$nombre.png") } catch { "sin foto: $nombre" }; $g.Dispose(); $f.Dispose()
}
"pantalla: $([System.Windows.Forms.Screen]::PrimaryScreen.Bounds)"
$suyo = "$env:LOCALAPPDATA\Fluira 5"
New-Item -ItemType Directory -Force $suyo | Out-Null
'{"seen":true,"welcomed":true,"meters":{"on":true},"aim":{"on":true}}' | Set-Content "$suyo\ajustes.json"
@{ items = @(@{ id = 1; name = 'Falso'; target = "$casa\Juego.exe"; arguments = 'borde 1280 720 8'; processes = 'Juego'; played = 5; resizes = $true; mode = @{ width = 1600; height = 900; hertz = 0 } }); next = 2 } | ConvertTo-Json -Depth 5 | Set-Content "$suyo\lanzador.json"
Start-Process $Fluira; Start-Sleep 14; Foto '0-abierta'
# ¿Heredan los programas la prioridad de memoria de quien los abre?
foreach ($p in 5, 2) { [Vigia]::Memory($p); Remove-Item "$casa\juego.txt" -ErrorAction SilentlyContinue; Start-Process "$casa\Juego.exe" 'borde 0 0 1' -Wait; "abierto con memoria ${p}: $((Get-Content "$casa\juego.txt" -Encoding UTF8)[0])" }
foreach ($caso in @(@('borde', 0, 0), @('borde', 1280, 720), @('exclusivo', 1280, 720), @('borde', 0, 0, 'tecla'), @('exclusivo', 1280, 720, 'tecla'))) {
    $nombre = $caso -join '-'; $tecla = $caso.Count -gt 3; $caso = $caso[0..2]
    [Vigia]::Start("$salida\$nombre.txt")
    Remove-Item "$casa\juego.txt" -ErrorAction SilentlyContinue
    $j = Start-Process "$casa\Juego.exe" "$($caso -join ' ') $(if ($tecla) { 14 } else { 8 })" -WorkingDirectory $casa -PassThru
    Start-Sleep 5
    if ($tecla) {
        Start-Sleep 5; "$(Get-Date -Format HH:mm:ss.fff) tecla de Windows"; [Vigia]::Win(); Start-Sleep 2; Foto "$nombre-barra"
        "$(Get-Date -Format HH:mm:ss.fff) otra vez"; [Vigia]::Win(); Start-Sleep 2; Foto "$nombre-inicio"
        "$(Get-Date -Format HH:mm:ss.fff) pulsa en el juego"; [Vigia]::Click(200, 300); Start-Sleep 1
    }
    Foto "$nombre-jugando"; $j.WaitForExit(20000) | Out-Null; Start-Sleep 3; Foto "$nombre-despues"
    [Vigia]::Stop()
    "`n===== $nombre"; Get-Content "$casa\juego.txt" -Encoding UTF8; '--- lo que se ve'; Get-Content "$salida\$nombre.txt" -Encoding UTF8
}
"`n--- registro"; Get-Content "$suyo\registro.txt" -Encoding UTF8 -ErrorAction SilentlyContinue
"abiertos: $(@(Get-Process Fluira -ErrorAction SilentlyContinue).Count)"
