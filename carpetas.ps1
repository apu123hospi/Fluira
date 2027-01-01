# Abre un juego de mentira desde el lanzador de Fluira, con una tienda de mentira que también saca Documentos, y dice qué carpetas quedan a la vista.
#     ./carpetas.ps1 -Fluira Fluira.exe
param([string] $Fluira = './Fluira.exe', [int] $Juegos = 272, [int] $X = 385, [int] $Y = 370)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -TypeDefinition (Get-Content vigia.cs -Raw)
[Vigia]::SetProcessDPIAware() | Out-Null
$salida = "$PWD\salida"; $casa = 'C:\Pruebas\Falso'
New-Item -ItemType Directory -Force $salida, $casa | Out-Null
Add-Type -TypeDefinition (Get-Content juego.cs -Raw) -ReferencedAssemblies System.Windows.Forms, System.Drawing -OutputAssembly "$casa\Juego.exe" -OutputType WindowsApplication -IgnoreWarnings
try { Set-DisplayResolution -Width 1920 -Height 1080 -Force | Out-Null } catch {}
# La tienda: abre el juego, y con «estorbo» le pide al Explorador algo que no entiende, que es cuando enseña Documentos.
Set-Content "$casa\epic.ps1" @"
Start-Process '$casa\Juego.exe' 'borde 0 0 12'
switch (Get-Content '$casa\modo.txt') {
    'estorbo' { Start-Sleep 3; Start-Process explorer.exe 'C:\no-existe\nada' }
    'otra' { Start-Sleep 3; Start-Process explorer.exe }
}
"@
$k = 'HKCU:\Software\Classes\com.epicgames.launcher'
New-Item "$k\shell\open\command" -Force | Out-Null; Set-ItemProperty $k '(default)' 'URL:Epic'; Set-ItemProperty $k 'URL Protocol' ''
Set-ItemProperty "$k\shell\open\command" '(default)' "powershell.exe -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$casa\epic.ps1`" `"%1`""
function Foto($n) { $z = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds; $f = New-Object System.Drawing.Bitmap $z.Width, $z.Height; $g = [System.Drawing.Graphics]::FromImage($f); try { $g.CopyFromScreen($z.Location, [System.Drawing.Point]::Empty, $z.Size); $f.Save("$salida\$n.png") } catch { "sin foto $n" }; $g.Dispose(); $f.Dispose() }
$shell = New-Object -ComObject Shell.Application
function Carpetas { (@($shell.Windows() | ForEach-Object { try { "$($_.LocationName)[$($_.HWND) $(if ([Vigia]::Small([IntPtr]$_.HWND)) { 'minimizada' } else { 'a la vista' })]" } catch {} }) -join ', ') }
$suyo = "$env:LOCALAPPDATA\Fluira 5"; New-Item -ItemType Directory -Force $suyo | Out-Null
$epic = 'com.epicgames.launcher://apps/9773aa1a%3A530145df%3ASugar?action=launch&silent=true'
foreach ($c in 'sin', 'estorbo', 'otra', 'carpeta') {
    Get-Process Fluira, Juego -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2
    @($shell.Windows()) | ForEach-Object { try { $_.Quit() } catch {} }
    '{"seen":true,"welcomed":true,"live":false,"tongue":"Spanish","island":false}' | Set-Content "$suyo\ajustes.json"
    @{ items = @(@{ id = 1; name = 'Falso'; target = $epic; folder = $casa; processes = 'Juego'; played = 5; resizes = ($c -ne 'sin'); mode = @{ width = 1600; height = 900; hertz = 0 } }); next = 2 } | ConvertTo-Json -Depth 5 | Set-Content "$suyo\lanzador.json"
    Set-Content "$casa\modo.txt" $c
    if ($c -eq 'carpeta') { Start-Process explorer.exe 'shell:Personal'; Start-Sleep 4; $shell.Windows() | ForEach-Object { [Vigia]::Hide([IntPtr]$_.HWND) }; Start-Sleep 1 }
    Start-Process $Fluira; Start-Sleep 12
    $v = [Vigia]::Window('Fluira5Ventana'); "== $c; ventana $($v -join ',')"
    # Juegos, y «Jugar».
    [Vigia]::Click($v[0] + 120, $v[1] + $Juegos); Start-Sleep 2; Foto "$c-1"
    "antes: $(Carpetas)"
    [Vigia]::Click($v[0] + $X, $v[1] + $Y)
    $jugado = $false; $vista = $false
    foreach ($i in 1..8) { Start-Sleep 2; if (Get-Process Juego -ErrorAction SilentlyContinue) { $jugado = $true }; if ((Carpetas) -match 'a la vista') { $vista = $true }; "$($i*2) s: $(Carpetas) | juego $(@(Get-Process Juego -ErrorAction SilentlyContinue).Count)"; if ($i -in 1, 3) { Foto "$c-$($i+1)" } }
    $queda = (Carpetas) -match 'a la vista'; $salio = (Carpetas) -ne ''
    if ($jugado -and -not $queda -and ($c -eq 'sin' -or $salio)) { "OK: ${c}: el juego se abre, y no queda ninguna carpeta delante (se ha llegado a ver: $vista)" } else { "FALLO: ${c}: juego $jugado, carpeta delante $queda, ha salido $salio" }
}
'--- registro'; Get-Content "$suyo\registro.txt" -Encoding UTF8 | Select-Object -Last 25
