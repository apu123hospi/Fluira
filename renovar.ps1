# Actualiza Fluira desde su botón en un Windows de verdad, con un servidor de este mismo equipo que hace de GitHub.
# `Vieja.exe` es una compilada con --features local, que es la que acepta otro servidor; `Fluira.exe`, la que se reparte.
param([string] $Vieja = './Vieja.exe', [string] $Nueva = './Fluira.exe', [switch] $Sola)
$ErrorActionPreference = 'Stop'
$script:fallos = 0
function Mira($bien, $que) { if ($bien) { "OK: $que" } else { "FALLO: $que"; $script:fallos++ } }
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -TypeDefinition (Get-Content "$PSScriptRoot/vigia.cs" -Raw)
[Vigia]::SetProcessDPIAware() | Out-Null
New-Item -ItemType Directory -Force salida | Out-Null
try { Set-DisplayResolution -Width 1920 -Height 1080 -Force | Out-Null } catch {}
$salida = "$PWD\salida"
$sitio = Join-Path $env:TEMP 'fluira-renovar'; $suyo = "$env:LOCALAPPDATA\Fluira 5"
$huella = (Get-FileHash $Nueva).Hash.ToLowerInvariant()

$servidor = Start-Job -ArgumentList (Resolve-Path $Nueva).Path, $huella -ScriptBlock {
    param($nueva, $huella)
    $bytes = [IO.File]::ReadAllBytes($nueva)
    $oye = New-Object Net.HttpListener; $oye.Prefixes.Add('http://127.0.0.1:8099/'); $oye.Start()
    while ($true) {
        $c = $oye.GetContext(); $r = $c.Response
        "$($c.Request.Url.AbsolutePath)"
        # El modo lo dice un archivo: con «mala», la huella no es la del programa.
        $modo = Get-Content "$env:TEMP\fluira-modo.txt" -ErrorAction SilentlyContinue
        # Con «cambia», al ir a bajarla ya se ha publicado otra.
        if ($modo -eq 'cambia' -and $c.Request.Url.AbsolutePath -like '*9.8.7.exe') { $script:otra = $true }
        $cual = if ($modo -eq 'cambia' -and $script:otra) { '9.8.8' } else { '9.8.7' }
        $dice = if ($modo -eq 'mala') { '0' * 64 } else { $huella }
        $aviso = '{"version":"' + $cual + '","minimum":"' + $(if ($modo -eq 'obliga') { '9.8.7' } else { '5.0.0' }) + '","file":"versiones/Fluira-' + $cual + '.exe","size":' + $bytes.Length + ',"sha256":"' + $dice + '","notes":["Prueba"],"notes_en":["Test"]}'
        $sale = switch -Wildcard ($c.Request.Url.AbsolutePath) { '*/version.json' { , [Text.Encoding]::UTF8.GetBytes($aviso) } "*/Fluira-$(if ($modo -eq 'cambia') { '9.8.8' } else { '9.8.7' }).exe" { , $bytes } default { $r.StatusCode = 404; , [byte[]]@() } }
        $r.ContentLength64 = $sale.Length; $r.OutputStream.Write($sale, 0, $sale.Length); $r.Close()
    }
}
function Foto($nombre) {
    $z = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds; $f = New-Object System.Drawing.Bitmap $z.Width, $z.Height
    $g = [System.Drawing.Graphics]::FromImage($f); $g.CopyFromScreen($z.Location, [System.Drawing.Point]::Empty, $z.Size)
    $f.Save("$salida\$nombre.jpg", [System.Drawing.Imaging.ImageFormat]::Jpeg); $g.Dispose(); $f.Dispose()
}
function Cierra { Get-Process Fluira -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2 }
function Abre($modo, $como = '"way":"Tell","moved":true', $con = @()) {
    Cierra
    Remove-Item $sitio, $suyo -Recurse -Force -ErrorAction SilentlyContinue
    New-Item -ItemType Directory -Force $sitio, $suyo | Out-Null
    Copy-Item $Vieja "$sitio\Fluira.exe"
    Set-Content "$env:TEMP\fluira-modo.txt" $modo
    [IO.File]::WriteAllText("$suyo\ajustes.json", '{"seen":true,"welcomed":true,"live":false,"tongue":"Spanish","pets":{"on":true},"updates":{' + $como + '}}')
    $env:FLUIRA_AVISO = '8099'
    if ($con) { Start-Process "$sitio\Fluira.exe" $con -WorkingDirectory $sitio } else { Start-Process "$sitio\Fluira.exe" -WorkingDirectory $sitio }
    Start-Sleep 12
}
# Mientras se cambia no se deja leer: todavía no.
function Es-Nueva { try { (Get-FileHash "$sitio\Fluira.exe" -ErrorAction Stop).Hash -eq $huella } catch { $false } }
function Limpio { -not (Test-Path "$sitio\Fluira.nueva.exe") }
function Espera($segundos, [scriptblock] $que) { for ($i = 0; $i -lt $segundos; $i++) { if (& $que) { return $true }; Start-Sleep 1 }; $false }
function Boton { [Vigia]::Click($script:v[0] + 890, $script:v[1] + 248) }
# Ajustes → Actualizaciones → «Buscar ahora».
function Busca {
    $script:v = [Vigia]::Window('Fluira5Ventana')
    [Vigia]::Click($v[0] + 141, $v[1] + 497); [Vigia]::Click($v[0] + 467, $v[1] + 135); Start-Sleep 1
    Boton; Start-Sleep 3
}

# Sola: con los ajustes que dejó la 5.2.2, sin tocar nada. Tarda: mira a los dos minutos, y espera a que lleve cinco sin usarse.
if ($Sola) {
    Abre 'buena' '"way":"Tell"' '--segundo-plano'
    Mira (-not (Es-Nueva)) 'recién abierta no cambia nada'
    $t = Get-Date
    Mira (Espera 480 { Es-Nueva }) "se pone sola ($([int]((Get-Date) - $t).TotalSeconds) s)"
    Start-Sleep 15; Foto 'sola-1'
    $p = @(Get-Process Fluira -ErrorAction SilentlyContinue)
    Mira ($p.Count -gt 0 -and $p[0].Path -eq "$sitio\Fluira.exe") "y se vuelve a abrir ($($p.Count) procesos)"
    Mira ([Vigia]::Window('Fluira5Ventana')[2] -eq 0) 'sin sacar su ventana'
    Abre 'obliga' '"way":"Alone","moved":true,"minimum":[9,8,7]'
    Mira (Espera 60 { Es-Nueva }) 'al abrir una que ya no vale, se pone sin preguntar'
    Start-Sleep 10; Foto 'sola-2'; Mira ([bool](Get-Process Fluira -ErrorAction SilentlyContinue)) 'y se abre'
    '--- registro'; Get-Content "$suyo\registro.txt" -Encoding UTF8 | Select-Object -Last 15
    Receive-Job $servidor | Select-Object -Last 8
    Stop-Job $servidor; Cierra
    exit [int][bool]$script:fallos
}

Abre 'mala'; Busca; Foto 'mala-1'; Boton; Start-Sleep 25; Foto 'mala-2'
Mira (-not (Es-Nueva) -and (Limpio)) 'si la huella no es la del aviso no se pone, y no deja nada'
Mira ([bool](Get-Process Fluira -ErrorAction SilentlyContinue)) 'y la de antes sigue abierta'

Abre 'cambia'; Busca; Boton; Start-Sleep 8; Foto 'cambia-1'
Mira (-not (Es-Nueva)) 'si entretanto sale otra, no se pone sin pedirla'
Boton; Mira (Espera 60 { Es-Nueva }) 'y con otra pulsación, sí'

Abre 'buena'; Busca; Foto 'buena-1'
Mira (-not (Es-Nueva)) 'antes de pulsar no cambia nada'
Boton; Start-Sleep -Milliseconds 700; Foto 'buena-2'
Mira (Espera 60 { Es-Nueva }) 'con el botón se pone la nueva'
Start-Sleep 12; Foto 'buena-3'
$p = @(Get-Process Fluira -ErrorAction SilentlyContinue)
Mira ($p.Count -gt 0 -and $p[0].Path -eq "$sitio\Fluira.exe") "y se vuelve a abrir sola ($($p.Count) procesos)"
Mira ((Get-Content "$suyo\ajustes.json" -Raw) -match '"pets":\s*\{[^}]*"on":\s*true') 'con los ajustes que había'

# La mínima se aprende al preguntar. La próxima vez que se abra, no deja seguir.
Abre 'obliga'; Busca; Start-Sleep 2; Cierra
Start-Process "$sitio\Fluira.exe" -WorkingDirectory $sitio; Start-Sleep 6; Foto 'obliga-1'
[System.Windows.Forms.SendKeys]::SendWait('{ENTER}'); Start-Sleep 5
Mira (-not (Es-Nueva) -and -not (Get-Process Fluira -ErrorAction SilentlyContinue)) 'un Intro sin querer no la acepta'
Start-Process "$sitio\Fluira.exe" -WorkingDirectory $sitio; Start-Sleep 6
[System.Windows.Forms.SendKeys]::SendWait('{LEFT}{ENTER}')
Mira (Espera 60 { Es-Nueva }) 'y diciendo que sí se pone'
Start-Sleep 10; Mira ([bool](Get-Process Fluira -ErrorAction SilentlyContinue)) 'y se abre'
'--- registro'; Get-Content "$suyo\registro.txt" -Encoding UTF8 | Select-Object -Last 25
'--- servidor'; Receive-Job $servidor | Select-Object -Last 20
Stop-Job $servidor; Cierra
if ($script:fallos) { exit 1 }
