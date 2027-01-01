# Instala el paquete de Microsoft Store en un Windows de verdad, encima del que ya hay publicado, y mira que se abra, que guarde donde debe y que se vaya entero.
#
#     ./prueba.ps1 -Nuevo Fluira-5.2.0.msix -Antes Fluira-3.10.0.msix
#
# La tienda lo firma ella: aquí se firma con un certificado de usar y tirar, que solo vale en este ordenador.
param([Parameter(Mandatory)] [string] $Nuevo, [string] $Antes)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
$fallos = @()
function Mira($bien, $texto) { if ($bien) { "OK: $texto" } else { "FALLO: $texto"; $script:fallos += $texto } }
function Foto($nombre) {
    $zona = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
    $foto = New-Object System.Drawing.Bitmap $zona.Width, $zona.Height
    $lienzo = [System.Drawing.Graphics]::FromImage($foto); $lienzo.CopyFromScreen($zona.Location, [System.Drawing.Point]::Empty, $zona.Size)
    New-Item -ItemType Directory -Force capturas | Out-Null
    $foto.Save("$PWD\capturas\$nombre.png"); $lienzo.Dispose(); $foto.Dispose()
}
Set-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\AppModelUnlock' AllowAllTrustedApps 1 -Type DWord -Force -ErrorAction SilentlyContinue
$quien = 'CN=B9FE9B01-2C81-400E-A963-48796D625684'
$cert = New-SelfSignedCertificate -Type Custom -Subject $quien -KeyUsage DigitalSignature -CertStoreLocation Cert:\CurrentUser\My -TextExtension '2.5.29.37={text}1.3.6.1.5.5.7.3.3', '2.5.29.19={text}'
Export-Certificate -Cert $cert -FilePath cert.cer | Out-Null
Import-Certificate -FilePath cert.cer -CertStoreLocation Cert:\LocalMachine\TrustedPeople | Out-Null
$firma = Get-ChildItem 'C:\Program Files (x86)\Windows Kits\10\bin\*\x64\signtool.exe' | Sort-Object FullName | Select-Object -Last 1
function Instala($paquete) {
    & $firma.FullName sign /fd SHA256 /sha1 $cert.Thumbprint $paquete | Out-Null
    if ($LASTEXITCODE) { throw "no se puede firmar $paquete" }
    Add-AppxPackage $paquete -ForceApplicationShutdown
}
if ($Antes) {
    Instala $Antes
    $p = Get-AppxPackage apu123hospi.Fluira
    "Antes: $($p.Version)"
    # Lo que habría dejado la de antes.
    $estado = "$env:LOCALAPPDATA\Packages\$($p.PackageFamilyName)\LocalState"
    New-Item -ItemType Directory -Force $estado | Out-Null
    '{"Language":2}' | Set-Content "$estado\ajustes.json"
}
Instala $Nuevo
$p = Get-AppxPackage apu123hospi.Fluira
Mira (@($p).Count -eq 1) "queda uno solo: $($p.Version)"
$estado = "$env:LOCALAPPDATA\Packages\$($p.PackageFamilyName)\LocalState"
if ($Antes) { Mira (Test-Path "$estado\ajustes.json") 'lo que había guardado la de antes sigue ahí' }
Start-Process "shell:AppsFolder\$($p.PackageFamilyName)!Fluira"
Start-Sleep 25
$abiertos = @(Get-Process Fluira -ErrorAction SilentlyContinue)
$abiertos | ForEach-Object { "  $($_.Id) $($_.Path)" }
Mira ($abiertos.Count -ge 1 -and $abiertos[0].Path -like '*WindowsApps*') 'se abre desde el paquete'
Foto '1-abierta'
$registro = "$estado\Fluira 5\registro.txt"
Mira (Test-Path $registro) 'guarda lo suyo en la carpeta del paquete'
$texto = Get-Content $registro -Raw -ErrorAction SilentlyContinue
Mira ($texto -like '*de Microsoft Store*') 'sabe que es la de la tienda'
Mira (-not (Test-Path "$env:LOCALAPPDATA\Fluira 5")) 'no deja nada fuera'
Mira (-not (Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' -Name Fluira -ErrorAction SilentlyContinue)) 'no se apunta en la lista de inicio de siempre'
Start-Sleep 20
Mira (@(Get-Process Fluira -ErrorAction SilentlyContinue).Count -ge 1) 'sigue abierta'
Foto '2-mas-tarde'
'--- registro.txt'; $texto
Get-Process Fluira -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Sleep 3
Get-AppxPackage apu123hospi.Fluira | Remove-AppxPackage
Start-Sleep 3
Mira (-not (Test-Path "$estado\Fluira 5")) 'al desinstalarla se va todo'
if ($fallos) { "Han fallado $($fallos.Count)"; exit 1 }
