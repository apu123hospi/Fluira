<#
Firma una versión de Fluira para que los equipos la acepten. Se usa en el ordenador del dueño y no hace falta instalar nada.

    powershell -ExecutionPolicy Bypass -File firmar.ps1 -Crear      Hace la llave. Solo una vez en la vida.
    powershell -ExecutionPolicy Bypass -File firmar.ps1             Firma lo que hay publicado.
    … -Desde carpeta                                                Firma lo que hay en una carpeta, antes de subirlo.

La llave es un archivo cifrado con una contraseña. No se sube a GitHub, no se manda por ningún chat y no se le da a nadie, tampoco a una IA: quien la tenga puede
poner su programa en el equipo de todos. Si se pierde, los que ya tienen Fluira no se podrán actualizar solos nunca más: hay que tener una copia en otro sitio.

Guarda también este archivo a su lado y usa siempre ese, sin bajarlo otra vez: así nadie te puede dar uno cambiado.

Lo que sale, version.firmada, sí se puede enseñar: se sube al lado de version.json.
#>
param(
    [switch] $Crear,
    [string] $Llave = (Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'Fluira - llave de las actualizaciones.json'),
    [string] $Desde = 'https://raw.githubusercontent.com/apu123hospi/Fluira/main',
    [string] $Salida,
    [string] $Version, # La que se va a firmar. Si no se dice, se pregunta.
    [string] $Probada, # La huella del programa que se ha probado. Si no se dice, se pregunta.
    [Security.SecureString] $Clave
)
$ErrorActionPreference = 'Stop'
$Vueltas = 600000
$Utf8 = New-Object Text.UTF8Encoding $false
$Sha256 = [Security.Cryptography.HashAlgorithmName]::SHA256

function Entera([string] $ruta) { $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($ruta) }
function EnDireccion([byte[]] $bytes) { [Convert]::ToBase64String($bytes).TrimEnd('=').Replace('+', '-').Replace('/', '_') }
function AlAzar([int] $cuantos) { $r = [Security.Cryptography.RandomNumberGenerator]::Create(); $b = New-Object byte[] $cuantos; $r.GetBytes($b); $r.Dispose(); , $b }
function Copia([string] $texto) { try { Set-Clipboard -Value $texto; 'Ya está copiado: solo hay que pegarlo.' } catch { } }

function Pide([string] $que) {
    $escrita = Read-Host $que -AsSecureString
    if ($escrita.Length -eq 0) { throw 'No has escrito ninguna contraseña.' }
    $escrita
}

# De la contraseña salen dos llaves: una cifra y la otra dice si alguien ha tocado el archivo.
function Deriva([Security.SecureString] $clave, [byte[]] $sal, [int] $vueltas) {
    $puntero = [Runtime.InteropServices.Marshal]::SecureStringToGlobalAllocUnicode($clave)
    try { $letras = [Text.Encoding]::UTF8.GetBytes([Runtime.InteropServices.Marshal]::PtrToStringUni($puntero)) }
    finally { [Runtime.InteropServices.Marshal]::ZeroFreeGlobalAllocUnicode($puntero) }
    $lento = New-Object Security.Cryptography.Rfc2898DeriveBytes $letras, $sal, $vueltas, $Sha256
    try { , $lento.GetBytes(64) } finally { $lento.Dispose(); [Array]::Clear($letras, 0, $letras.Length) }
}

function Sello([byte[]] $llaves, $datos) {
    $mac = New-Object Security.Cryptography.HMACSHA256 (, [byte[]] $llaves[32..63])
    try { [Convert]::ToBase64String($mac.ComputeHash($Utf8.GetBytes(('fluira-llave-1', $datos.vueltas, $datos.sal, $datos.vector, $datos.cifrada, $datos.publica) -join '|'))) }
    finally { $mac.Dispose() }
}

function Cifrador([byte[]] $llaves, [byte[]] $vector) {
    $aes = [Security.Cryptography.Aes]::Create()
    $aes.Mode = 'CBC'; $aes.Padding = 'PKCS7'; $aes.Key = [byte[]] $llaves[0..31]; $aes.IV = $vector
    $aes
}

function Abre([string] $ruta, [Security.SecureString] $clave) {
    $datos = [IO.File]::ReadAllText($ruta) | ConvertFrom-Json
    $llaves = Deriva $clave ([Convert]::FromBase64String($datos.sal)) $datos.vueltas
    if ((Sello $llaves $datos) -cne $datos.sello) { throw 'La contraseña no es esa, o el archivo de la llave está roto.' }
    $aes = Cifrador $llaves ([Convert]::FromBase64String($datos.vector))
    $cifrada = [Convert]::FromBase64String($datos.cifrada)
    $punto = [Convert]::FromBase64String($datos.publica)
    $p = New-Object Security.Cryptography.ECParameters
    $q = New-Object Security.Cryptography.ECPoint
    $q.X = [byte[]] $punto[1..32]; $q.Y = [byte[]] $punto[33..64]
    $p.Curve = [Security.Cryptography.ECCurve+NamedCurves]::nistP256
    $p.Q = $q
    $p.D = $aes.CreateDecryptor().TransformFinalBlock($cifrada, 0, $cifrada.Length)
    $aes.Dispose()
    $ec = [Security.Cryptography.ECDsa]::Create()
    $ec.ImportParameters($p)
    $ec
}

$Llave = Entera $Llave

if ($Crear) {
    if (Test-Path -LiteralPath $Llave) { throw "Ya hay una llave en $Llave. No se toca: con otra, los que ya tienen Fluira no aceptarían las versiones nuevas." }
    if (-not $Clave) {
        'La contraseña protege la llave. Que sea larga (varias palabras) y que no la uses en ningún otro sitio. Apúntala en papel: no se puede recuperar.'
        $Clave = Pide 'Contraseña'
        $otra = Pide 'Otra vez'
        $una, $dos = (New-Object Net.NetworkCredential '', $Clave).Password, (New-Object Net.NetworkCredential '', $otra).Password
        if ($una -cne $dos) { throw 'No son iguales. Empieza otra vez.' }
    }
    if ($Clave.Length -lt 14) { throw 'Es muy corta: 14 letras como poco.' }
    'Haciendo la llave…'
    $ec = [Security.Cryptography.ECDsa]::Create([Security.Cryptography.ECCurve+NamedCurves]::nistP256)
    $p = $ec.ExportParameters($true)
    if ($p.D.Length -ne 32 -or $p.Q.X.Length -ne 32 -or $p.Q.Y.Length -ne 32) { throw 'Windows ha hecho una llave rara. Prueba otra vez.' }
    $sal, $vector = (AlAzar 16), (AlAzar 16)
    $llaves = Deriva $Clave $sal $Vueltas
    $aes = Cifrador $llaves $vector
    $datos = [ordered]@{
        que     = 'La llave con la que se firman las versiones de Fluira. No se comparte con nadie.'
        vueltas = $Vueltas
        sal     = [Convert]::ToBase64String($sal)
        vector  = [Convert]::ToBase64String($vector)
        cifrada = [Convert]::ToBase64String($aes.CreateEncryptor().TransformFinalBlock($p.D, 0, 32))
        publica = [Convert]::ToBase64String([byte[]] (@(4) + $p.Q.X + $p.Q.Y))
    }
    $datos.sello = Sello $llaves $datos
    [Array]::Clear($p.D, 0, 32); $aes.Dispose()
    [IO.File]::WriteAllText($Llave, ($datos | ConvertTo-Json), $Utf8)
    # Que se pueda volver a abrir se sabe ahora, no el día que haga falta.
    $prueba = $Utf8.GetBytes('prueba')
    if (-not $ec.VerifyData($prueba, (Abre $Llave $Clave).SignData($prueba, $Sha256), $Sha256)) { Remove-Item -LiteralPath $Llave; throw 'La llave no ha salido bien. Prueba otra vez.' }
    ''
    "Hecha. Está en: $Llave"
    'Haz ahora una copia en un USB, y guárdalo lejos del ordenador.'
    ''
    'Esta otra es la pública, la que va dentro de Fluira. Se puede enseñar:'
    $datos.publica
    Copia $datos.publica
    return
}

if (-not (Test-Path -LiteralPath $Llave)) { throw "No está la llave en $Llave. Si nunca la has hecho, usa -Crear." }
$deInternet = $Desde -match '^https://'
if (-not $deInternet) { $Desde = Entera $Desde }
function Trae([string] $nombre) {
    if (-not $deInternet) { return , [IO.File]::ReadAllBytes((Join-Path $Desde $nombre)) }
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    $web = New-Object Net.WebClient
    try { , $web.DownloadData("$($Desde.TrimEnd('/'))/$nombre") } finally { $web.Dispose() }
}

$aviso = Trae 'version.json'
$dice = $Utf8.GetString($aviso) | ConvertFrom-Json
if ($dice.version -notmatch '^\d+\.\d+\.\d+$' -or $dice.file -cne "versiones/Fluira-$($dice.version).exe") { throw 'version.json no está bien hecho.' }
$programa = Trae $dice.file
$sha = [Security.Cryptography.SHA256]::Create()
$huella = [BitConverter]::ToString($sha.ComputeHash($programa)).Replace('-', '').ToLowerInvariant()
if ($programa.Length -ne $dice.size -or $huella -ne $dice.sha256) { throw 'El programa no es el que dice version.json. No se firma.' }

''
"  Fluira $($dice.version), del $($dice.date)"
"  $([Math]::Round($programa.Length / 1MB, 1)) MB"
@($dice.notes) | Select-Object -First 5 | ForEach-Object { "  - $_" }
''
if (-not $Version) {
    'Fírmala solo si es la que acabas de decidir publicar. Todos los que tienen Fluira la van a aceptar.'
    $Version = Read-Host 'Para firmarla, escribe su número'
}
if ($Version -cne $dice.version) { throw 'No es ese número. No se ha firmado nada.' }
# La de version.json no sirve: está en el mismo sitio que el programa, y quien cambie uno puede cambiar los dos.
if (-not $Probada) { $Probada = Read-Host 'Pega la huella del programa que se ha probado (64 letras y números). No la copies de GitHub' }
if ($Probada.Trim() -ne $huella) { throw 'Lo que hay subido no es el programa que se probó. No se firma: puede que alguien lo haya cambiado.' }
if (-not $Clave) { $Clave = Pide 'Contraseña de la llave' }
$ec = Abre $Llave $Clave
$firma = $ec.SignData($aviso, $Sha256)
if ($firma.Length -ne 64 -or -not $ec.VerifyData($aviso, $firma, $Sha256)) { throw 'La firma no ha salido bien. Prueba otra vez.' }
$ec.Dispose()
$texto = "$(EnDireccion $aviso).$(EnDireccion $firma)"
if (-not $Salida) { $Salida = if ($deInternet) { Join-Path ([Environment]::GetFolderPath('Desktop')) 'version.firmada' } else { Join-Path $Desde 'version.firmada' } }
$Salida = Entera $Salida
[IO.File]::WriteAllText($Salida, "$texto`n", $Utf8)
"Firmada. Está en: $Salida"
'Falta subirla al repositorio público, al lado de version.json.'
Copia $texto
