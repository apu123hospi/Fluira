# Prueba tools/firmar.ps1 con una llave de usar y tirar: que firma lo que debe, y que no firma lo que no. Vale en Windows PowerShell, que es el que trae todo el mundo.
param([string] $Muestra) # Aquí deja la llave pública y lo firmado, para las pruebas de update.rs.
$ErrorActionPreference = 'Stop'
$firmar = Join-Path $PSScriptRoot '../../tools/firmar.ps1'
$sitio = Join-Path ([IO.Path]::GetTempPath()) ('fluira-firma-' + [Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Force "$sitio/versiones" | Out-Null
$fallos = @()
function Mirar($bien, $texto) { if ($bien) { "OK: $texto" } else { "FALLO: $texto"; $script:fallos += $texto } }
function Secreto($texto) { $s = New-Object Security.SecureString; $texto.ToCharArray() | ForEach-Object { $s.AppendChar($_) }; $s }
function Falla([scriptblock] $que, $parte) { try { & $que | Out-Null; $false } catch { $_.Exception.Message -like "*$parte*" } }
function Bytes($texto) { $t = $texto.Replace('-', '+').Replace('_', '/'); , [Convert]::FromBase64String($t.PadRight([Math]::Ceiling($t.Length / 4) * 4, '=')) }
$utf8 = New-Object Text.UTF8Encoding $false

try {
    $llave, $clave = "$sitio/llave.json", (Secreto 'una de usar y tirar')
    Mirar (Falla { & $firmar -Crear -Llave $llave -Clave (Secreto 'corta') } 'muy corta') 'no admite una contraseña corta'
    $dicho = & $firmar -Crear -Llave $llave -Clave $clave
    $guardada = [IO.File]::ReadAllText($llave) | ConvertFrom-Json
    Mirar ($dicho -contains $guardada.publica) 'enseña la llave pública'
    Mirar ((Bytes $guardada.publica).Length -eq 65) 'la llave pública mide lo que tiene que medir'
    Mirar (Falla { & $firmar -Crear -Llave $llave -Clave $clave } 'Ya hay una llave') 'no pisa la que ya hay'

    $programa = $utf8.GetBytes('Esto hace de programa')
    [IO.File]::WriteAllBytes("$sitio/versiones/Fluira-9.8.7.exe", $programa)
    $huella = [BitConverter]::ToString([Security.Cryptography.SHA256]::Create().ComputeHash($programa)).Replace('-', '').ToLowerInvariant()
    $aviso = '{ "version": "9.8.7", "minimum": "5.0.0", "file": "versiones/Fluira-9.8.7.exe", "size": ' + $programa.Length + ', "sha256": "' + $huella + '", "date": "2026-12-29", "notes": ["Ñandú"], "notes_en": ["Rhea"] }'
    [IO.File]::WriteAllText("$sitio/version.json", $aviso, $utf8)

    Mirar (Falla { & $firmar -Llave $llave -Clave (Secreto 'otra contraseña cualquiera') -Desde $sitio -Version '9.8.7' -Probada $huella } 'no es esa') 'con otra contraseña no firma'
    Mirar (Falla { & $firmar -Llave $llave -Clave $clave -Desde $sitio -Version '9.8.6' } 'No es ese') 'si se dice otra versión no firma'
    Mirar (Falla { & $firmar -Llave $llave -Clave $clave -Desde $sitio -Version '9.8.7' -Probada ('0' * 64) } 'no es el programa que se probó') 'si no es el que se probó no firma'
    Mirar (-not (Test-Path "$sitio/version.firmada")) 'y no deja nada'
    & $firmar -Llave $llave -Clave $clave -Desde $sitio -Version '9.8.7' -Probada $huella | Out-Null
    $texto = [IO.File]::ReadAllText("$sitio/version.firmada")
    $partes = $texto.Trim().Split('.')
    Mirar ($partes.Count -eq 2 -and $utf8.GetString((Bytes $partes[0])) -ceq $aviso) 'lo firmado es version.json, letra a letra'

    # Solo con la pública, como en el equipo de cualquiera.
    $punto = Bytes $guardada.publica
    $p, $q = (New-Object Security.Cryptography.ECParameters), (New-Object Security.Cryptography.ECPoint)
    $q.X = [byte[]] $punto[1..32]; $q.Y = [byte[]] $punto[33..64]
    $p.Curve = [Security.Cryptography.ECCurve+NamedCurves]::nistP256; $p.Q = $q
    $ec = [Security.Cryptography.ECDsa]::Create(); $ec.ImportParameters($p)
    $como = [Security.Cryptography.HashAlgorithmName]::SHA256
    Mirar ($ec.VerifyData((Bytes $partes[0]), (Bytes $partes[1]), $como)) 'la firma es buena'
    Mirar (-not $ec.VerifyData($utf8.GetBytes($aviso.Replace('9.8.7', '9.9.9')), (Bytes $partes[1]), $como)) 'y no vale para otra versión'
    if ($Muestra) { [IO.File]::WriteAllText($Muestra, "$($guardada.publica)`n$texto", $utf8) }

    [IO.File]::WriteAllText("$sitio/versiones/Fluira-9.8.7.exe", 'Esto no es el programa.')
    Mirar (Falla { & $firmar -Llave $llave -Clave $clave -Desde $sitio -Version '9.8.7' -Probada $huella } 'No se firma') 'si el programa no es el del aviso no firma'
    [IO.File]::WriteAllBytes("$sitio/versiones/Fluira-9.8.7.exe", $programa)
    $guardada.publica = [Convert]::ToBase64String([byte[]] (@(4) + (1..64)))
    [IO.File]::WriteAllText($llave, ($guardada | ConvertTo-Json), $utf8)
    Mirar (Falla { & $firmar -Llave $llave -Clave $clave -Desde $sitio -Version '9.8.7' -Probada $huella } 'roto') 'si alguien ha tocado la llave lo dice'
} finally { Remove-Item -LiteralPath $sitio -Recurse -Force }
if ($fallos) { throw "Han fallado $($fallos.Count)" }
'Todo bien.'
