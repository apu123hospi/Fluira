# Prueba temporal: qué hace Windows de verdad cuando Fluira cambia su aspecto.
param([string] $Parte)
$ErrorActionPreference = 'Continue'
if ($Parte -cmatch '^(.*)-([A-D])$') { $Parte = $Matches[1]; $env:FLUIRA_LAB = $Matches[2] } # Cuál de las maneras.
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$aqui = $PSScriptRoot
$salida = "$aqui\salida"
New-Item -ItemType Directory -Force $salida, "$salida\fotos" | Out-Null
$sonda = "$aqui\Fluira.Tests.exe"
$cdb = Get-ChildItem 'C:\Program Files (x86)\Windows Kits\10\Debuggers\x64\cdb.exe', 'C:\Program Files\WindowsApps\Microsoft.WinDbg*\amd64\cdb.exe' -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty FullName
$env:CDB = $cdb

# Lo que se cierre solo deja un volcado.
$wer = 'HKLM:\SOFTWARE\Microsoft\Windows\Windows Error Reporting\LocalDumps'
New-Item $wer -Force | Out-Null
New-ItemProperty $wer DumpFolder -Value "$aqui\volcados" -PropertyType ExpandString -Force | Out-Null
New-ItemProperty $wer DumpType -Value 2 -PropertyType DWord -Force | Out-Null
New-Item -ItemType Directory -Force "$aqui\volcados" | Out-Null

function Efectos {
    Set-ItemProperty HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize EnableTransparency 1
    New-ItemProperty HKLM:\SOFTWARE\Microsoft\Windows\Dwm ForceEffectMode -Value 2 -PropertyType DWord -Force | Out-Null
    Stop-Process -Name dwm -Force
    Start-Sleep 5
}

# En qué está cada hilo de lo que se haya quedado colgado o se haya cerrado.
function Hilos {
    foreach ($volcado in Get-ChildItem "$aqui\volcados" -Filter *.dmp) {
        "---- $($volcado.Name)"
        if (-not $cdb) { 'no hay cdb'; continue }
        $texto = "$salida\$($volcado.BaseName).txt"
        $que = if ($volcado.Name -like 'Fluira*') { '.loadby sos clr; !threads; ~*e !clrstack; ~*kc 40; q' } elseif ($volcado.Name -match '^\w+\.exe\.') { '!analyze -v; ~*kc 60; q' } elseif ($volcado.Name -like 'atasco*') { '!runaway; ~*k 60; q' } else { '~*kc 60; q' }
        $proceso = Start-Process $cdb -ArgumentList '-z', "`"$($volcado.FullName)`"", '-y', '"srv*C:\simbolos*https://msdl.microsoft.com/download/symbols"', '-c', "`"$que`"" -RedirectStandardOutput $texto -NoNewWindow -PassThru
        if (-not $proceso.WaitForExit(240000)) { $proceso.Kill(); 'cdb no acaba' }
        Get-Content $texto -TotalCount $(if ($volcado.Name -like 'atasco*') { 1400 } else { 150 }) | Out-Host
    }
}

# Una tarjeta de sonido de mentira: estas máquinas no llevan ninguna.
function Altavoces {
    Set-Service AudioEndpointBuilder -StartupType Manual; Set-Service Audiosrv -StartupType Manual
    Start-Service AudioEndpointBuilder, Audiosrv -ErrorAction Continue
    try {
        Invoke-WebRequest https://download.vb-audio.com/Download_CABLE/VBCABLE_Driver_Pack45.zip -OutFile "$aqui\cable.zip" -ErrorAction Stop
        Expand-Archive "$aqui\cable.zip" "$aqui\cable" -Force
        $firmas = Get-ChildItem "$aqui\cable" -Filter *.cat | ForEach-Object { (Get-AuthenticodeSignature $_.FullName).SignerCertificate } | Where-Object { $_ } | Sort-Object Thumbprint -Unique
        foreach ($firma in $firmas) { Export-Certificate -Cert $firma -FilePath "$aqui\cable.cer" | Out-Null; Import-Certificate "$aqui\cable.cer" -CertStoreLocation Cert:\LocalMachine\TrustedPublisher | Out-Null; "firma: $($firma.Subject)" }
        $instala = Start-Process "$aqui\cable\VBCABLE_Setup_x64.exe" -ArgumentList '-i', '-h' -WorkingDirectory "$aqui\cable" -PassThru
        if (-not $instala.WaitForExit(60000)) { $instala.Kill(); 'el instalador del sonido no acaba' }
    } catch { "sin tarjeta de sonido: $_" }
    Start-Sleep 4
    Restart-Service AudioEndpointBuilder -Force -ErrorAction Continue
    Start-Service Audiosrv -ErrorAction Continue
    Start-Sleep 3
    Get-CimInstance Win32_SoundDevice | Format-Table Name, Status | Out-Host
    Get-PnpDevice -Class AudioEndpoint -ErrorAction SilentlyContinue | Format-Table FriendlyName, Status | Out-Host
}

function Sucesos {
    Get-WinEvent -FilterHashtable @{ LogName = 'Application'; StartTime = (Get-Date).AddMinutes(-12); Level = 1, 2 } -ErrorAction SilentlyContinue | Select-Object -First 12 | ForEach-Object { "{0:HH:mm:ss} {1} {2}: {3}" -f $_.TimeCreated, $_.ProviderName, $_.Id, ($_.Message -replace '\s+', ' ').Substring(0, [Math]::Min(420, ($_.Message -replace '\s+', ' ').Length)) }
}

if ($Parte -like '*-grande') {
    # Como en muchos portátiles: todo al 150 %.
    $Parte = $Parte -replace '-grande', ''
    & $sonda pantalla 1920 1080
    & $sonda escala 150
}
else { & $sonda pantalla 1600 900 }
Start-Sleep 2
& $sonda esconde
& $sonda estado
switch ($Parte) {
    'mira' {
        & $sonda ventanas
        & $sonda foto "$salida\fotos\1-al-llegar.jpg"
        Efectos
        & $sonda estado
        & $sonda foto "$salida\fotos\2-con-efectos.jpg"
        foreach ($cosa in 'explorer', 'start', 'search', 'notices') {
            & $sonda abre $cosa
            Start-Sleep 4
            & $sonda ventanas
            & $sonda estado
            & $sonda foto "$salida\fotos\3-$cosa.jpg"
            if ($cosa -ne 'explorer') { & $sonda teclas esc; Start-Sleep 1 }
        }
        Get-ItemProperty HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System | Format-List EnableLUA, ConsentPromptBehaviorAdmin
        Get-ChildItem 'C:\Program Files (x86)\Windows Kits\10' -ErrorAction SilentlyContinue | Format-Table Name
    }
    'control' {
        # Lo mismo que «reinicio», sin Fluira: así se sabe qué es cosa suya y qué no.
        $vigila = Start-Process $sonda -ArgumentList 'vigila', '40', "$salida\fotos" -RedirectStandardOutput "$salida\vigila.txt" -NoNewWindow -PassThru
        Start-Sleep 5
        Stop-Process -Name explorer -Force
        $vigila.WaitForExit(90000) | Out-Null
        Get-Content "$salida\vigila.txt" | Out-Host
    }
    { $_ -in 'retratos', 'retratos-ingles', 'retratos-espanol' } {
        # Las fotos de la página del proyecto, en los dos idiomas.
        Set-LocalUser -Name $env:USERNAME -FullName 'Fluira' -ErrorAction Continue
        Set-Service WSearch -StartupType Manual -ErrorAction SilentlyContinue
        Start-Service WSearch -ErrorAction SilentlyContinue
        Efectos
        & $sonda oscuro 1
        Stop-Process -Name StartMenuExperienceHost, SearchHost, ShellExperienceHost -Force -ErrorAction SilentlyContinue
        Start-Sleep 3
        if ($Parte -ne 'retratos-espanol') { & $sonda retratos "$salida\fotos" "$aqui\retratos" en | Out-Host }
        if ($Parte -eq 'retratos-ingles') { break }
        $reloj = [Diagnostics.Stopwatch]::StartNew()
        $corto = @{}; if ($Parte -eq 'retratos-espanol') { $corto.ExcludeFeatures = $true } # Sin la voz, la escritura a mano ni lo demás.
        try { Install-Language es-ES @corto -ErrorAction Stop | Out-Host } catch { "sin idioma: $_" }
        "idioma en $([Math]::Round($reloj.Elapsed.TotalMinutes, 1)) min"
        Get-InstalledLanguage | Format-Table | Out-Host
        Set-WinUserLanguageList -LanguageList es-ES, en-US -Force -WarningAction SilentlyContinue
        Set-WinUILanguageOverride -Language es-ES
        Set-Culture es-ES
        New-ItemProperty 'HKCU:\Control Panel\Desktop' PreferredUILanguages -PropertyType MultiString -Value 'es-ES' -Force | Out-Null
        Stop-Process -Name explorer, StartMenuExperienceHost, SearchHost, ShellExperienceHost, ShellHost, RuntimeBroker -Force -ErrorAction SilentlyContinue
        Start-Sleep 9
        & $sonda esconde
        & $sonda retratos "$salida\fotos" "$aqui\retratos" es | Out-Host
    }
    { $_ -in 'programa', 'reinicio', 'desplome', 'adornos', 'equis', 'bolas', 'pasos' } {
        Efectos
        & $sonda oscuro 1
        $casa = "$env:LOCALAPPDATA\Fluira"
        New-Item -ItemType Directory -Force $casa | Out-Null
        $ajustes = if ($Parte -in 'adornos', 'equis', 'bolas', 'pasos') { $Parte } else { 'programa' }
        Copy-Item "$aqui\ajustes\$ajustes\*.json" $casa
        if ($Parte -eq 'adornos') { (Get-Content "$casa\fondo.json").Replace('AQUI', "$aqui\video.mp4".Replace('\', '\\')) | Set-Content "$casa\fondo.json" }
        if ($Parte -eq 'equis') { Start-Process notepad C:\Windows\win.ini; Start-Process notepad C:\Windows\system.ini; Start-Process notepad C:\Windows\System32\drivers\etc\hosts; Start-Process charmap }
        elseif ($Parte -notin 'adornos', 'bolas', 'pasos') { & $sonda abre explorer }
        Start-Sleep 3
        $cuanto = switch ($Parte) { 'pasos' { 215 } 'equis' { 55 } 'adornos' { 70 } 'bolas' { 10 } default { 95 } }
        $vigila = Start-Process $sonda -ArgumentList 'vigila', $cuanto, "$salida\fotos" -RedirectStandardOutput "$salida\vigila.txt" -NoNewWindow -PassThru
        Start-Sleep 2
        $fluira = Start-Process "$aqui\Fluira.exe" -PassThru
        function Recorre([string] $nombre) {
            foreach ($cosa in 'explorer', 'start', 'search', 'notices') {
                & $sonda abre $cosa
                Start-Sleep $(if ($cosa -eq 'search') { 8 } else { 5 })
                & $sonda foto "$salida\fotos\$nombre-$cosa.jpg"
                if ($cosa -ne 'explorer') { & $sonda teclas esc; Start-Sleep 1 }
            }
        }
        switch ($Parte) {
            'programa' {
                Start-Sleep 12
                Recorre 'con'
                Start-Sleep 1
                'Fluira se cierra de golpe'
                Stop-Process -Id $fluira.Id -Force
                Start-Sleep 5
                & $sonda foto "$salida\fotos\despues-de-golpe.jpg"
                & $sonda ventanas
            }
            { $_ -in 'reinicio', 'desplome' } {
                Start-Sleep 14
                & $sonda foto "$salida\fotos\antes-del-reinicio.jpg"
                if ($Parte -eq 'reinicio') { 'alguien reinicia el Explorador'; Stop-Process -Name explorer -Force }
                else { 'el Explorador falla'; & $sonda mata explorer C0000005 }
                Start-Sleep 9
                & $sonda foto "$salida\fotos\despues-del-reinicio.jpg"
                & $sonda ventanas
                & $sonda primera "$salida\fotos" primera
                & $sonda primera "$salida\fotos" segunda
                Recorre 'luego'
            }
            'adornos' {
                Start-Sleep 9
                & $sonda minimiza
                $uno = Get-Process Fluira | Measure-Object CPU -Sum
                Start-Sleep 20
                $dos = Get-Process Fluira | Measure-Object CPU -Sum
                "gasta $([Math]::Round(($dos.Sum - $uno.Sum) / 20 * 100, 1)) % de un nucleo"
                Get-Process Fluira | Format-Table Id, @{ n = 'Privada MB'; e = { [Math]::Round($_.PrivateMemorySize64 / 1MB) } }, @{ n = 'En uso MB'; e = { [Math]::Round($_.WorkingSet64 / 1MB) } }, CPU | Out-Host
                & $sonda ventanas
            }
            'bolas' {
                Start-Sleep 9
                & $sonda minimiza
                & $sonda bolas "$salida\fotos"
            }
            'pasos' {
                Start-Sleep 12
                & $sonda pasos "$salida\fotos"
            }
            'equis' {
                Start-Sleep 12
                & $sonda equis "$salida\fotos"
            }
        }
        $vigila.WaitForExit(150000) | Out-Null
        Get-Content "$salida\vigila.txt" | Out-Host
        "Fluira sigue: $(-not $fluira.HasExited)"
        Get-Content "$casa\error.log" -ErrorAction SilentlyContinue | Out-Host
        Get-ChildItem $casa | Format-Table Name, Length
        Get-Content "$casa\windows.json" -ErrorAction SilentlyContinue | Out-Host
    }
    { $_ -like 'lab-*' } {
        Efectos
        & $sonda oscuro 1
        Start-Sleep 2
        $prueba = Start-Process $sonda -ArgumentList 'lab', ($Parte -replace 'lab-', ''), "$salida\fotos" -RedirectStandardOutput "$salida\prueba.txt" -NoNewWindow -PassThru
        if (-not $prueba.WaitForExit(330000)) { 'LA PRUEBA NO ACABA'; $prueba.Kill() }
        Get-Content "$salida\prueba.txt" | Out-Host
    }
    { $_ -match '^(explorer|start|search|notices)(-claro)?$' } {
        Efectos
        & $sonda oscuro $(if ($Parte -like '*-claro') { 0 } else { 1 })
        Start-Sleep 2
        $cosa = $Parte -replace '-claro', ''
        $aspectos = switch ($Parte) {
            'explorer' { 'Cristal', 'Atardecer', 'Tinta', 'Escarcha' }
            'explorer-claro' { 'Cristal', 'Atardecer', 'Papel', 'Escarcha' }
            'notices' { 'Cristal', 'Atardecer', 'Escarcha' }
            default { 'Cristal', 'Atardecer', 'Tinta', 'Escarcha' }
        }
        $prueba = Start-Process $sonda -ArgumentList (@('aspectos', $cosa, "$salida\fotos") + $aspectos) -RedirectStandardOutput "$salida\prueba.txt" -NoNewWindow -PassThru
        if (-not $prueba.WaitForExit(310000)) { 'LA PRUEBA NO ACABA'; $prueba.Kill() }
        Get-Content "$salida\prueba.txt" | Out-Host
    }
    { $_ -like 'modos-*' } {
        Efectos
        & $sonda oscuro 1
        Start-Sleep 2
        $cosa, $aspecto = ($Parte -replace 'modos-', '') -split '-'
        $prueba = Start-Process $sonda -ArgumentList 'modos', $cosa, "$salida\fotos", $aspecto -RedirectStandardOutput "$salida\prueba.txt" -NoNewWindow -PassThru
        if (-not $prueba.WaitForExit(330000)) { 'LA PRUEBA NO ACABA'; $prueba.Kill() }
        Get-Content "$salida\prueba.txt" | Out-Host
    }
    { $_ -like 'vaiven*' } {
        Efectos
        & $sonda oscuro 1
        Start-Sleep 2
        $prueba = Start-Process $sonda -ArgumentList 'vaiven', "$salida\fotos", $(if ($env:VUELTAS) { $env:VUELTAS } else { 4 }) -RedirectStandardOutput "$salida\prueba.txt" -NoNewWindow -PassThru
        if (-not $prueba.WaitForExit(490000)) { 'LA PRUEBA NO ACABA'; $prueba.Kill() }
        Get-Content "$salida\prueba.txt" | Out-Host
    }
    { $_ -like 'tienda*' } {
        # El paquete de Microsoft Store, firmado aquí con un certificado de prueba que solo vale en esta máquina.
        $kit = Get-ChildItem 'C:\Program Files (x86)\Windows Kits\10\bin\10.*\x64\makeappx.exe' | Sort-Object { [version]$_.Directory.Parent.Name } | Select-Object -Last 1 -ExpandProperty DirectoryName
        "herramientas: $kit"
        $paquete = "$aqui\Fluira.msix"
        if (-not (Test-Path $paquete)) {
            & "$kit\makepri.exe" new /pr "$aqui\paquete" /cf "$aqui\indice.xml" /in Prueba.Fluira /of "$aqui\paquete\resources.pri" /o | Out-Host
            Copy-Item "$aqui\paquete\resources.pri" "$salida\resources.txt"
            & "$kit\makeappx.exe" pack /d "$aqui\paquete" /p $paquete /o | Select-Object -Last 4 | Out-Host
        }
        else {
            & "$kit\makeappx.exe" unpack /p $paquete /d "$aqui\suelto" /o | Select-Object -Last 4 | Out-Host
            Copy-Item "$aqui\suelto\resources.pri" "$aqui\resources.pri"
            if (Test-Path "$aqui\paquete") {
                # El índice de la herramienta de Microsoft con otros nombres, para compararlo con el que hace tools/tienda.py.
                foreach ($nombre in 'A.Fluira', '12345Alguien.Fluira', '55555UnNombreMuchoMasLargo.Fluira', 'AB12.Fluir') {
                    Remove-Item "$aqui\paquete\resources.pri" -ErrorAction SilentlyContinue
                    & "$kit\makepri.exe" new /pr "$aqui\paquete" /cf "$aqui\indice.xml" /in $nombre /of "$aqui\otro.pri" /o | Out-Null
                    Copy-Item "$aqui\otro.pri" "$salida\pri-$nombre.txt"
                }
            }
        }
        & "$kit\makepri.exe" dump /if $(if (Test-Path "$aqui\resources.pri") { "$aqui\resources.pri" } else { "$aqui\paquete\resources.pri" }) /of "$salida\indice.txt" /o | Out-Host
        $cert = New-SelfSignedCertificate -Type Custom -Subject ([xml](Get-Content "$aqui\suelto\AppxManifest.xml" -Raw)).Package.Identity.Publisher -KeyUsage DigitalSignature -FriendlyName Prueba -CertStoreLocation Cert:\CurrentUser\My -TextExtension @('2.5.29.37={text}1.3.6.1.5.5.7.3.3', '2.5.29.19={text}')
        Export-Certificate -Cert $cert -FilePath "$aqui\prueba.cer" | Out-Null
        Import-Certificate "$aqui\prueba.cer" -CertStoreLocation Cert:\LocalMachine\TrustedPeople | Out-Null
        & "$kit\signtool.exe" sign /fd SHA256 /sha1 $cert.Thumbprint $paquete | Out-Host
        if ($Parte -eq 'tienda-wack') {
            $revisa = 'C:\Program Files (x86)\Windows Kits\10\App Certification Kit\appcert.exe'
            if (-not (Test-Path $revisa)) { 'no hay App Certification Kit'; break }
            $proceso = Start-Process $revisa -ArgumentList 'test', '-appxpackagepath', $paquete, '-reportoutputpath', "$aqui\informe.xml" -PassThru -RedirectStandardOutput "$salida\wack.txt" -NoNewWindow
            if (-not $proceso.WaitForExit(560000)) { 'LA REVISIÓN NO ACABA'; $proceso.Kill() }
            Get-Content "$salida\wack.txt" -Tail 12 | Out-Host
            if (Test-Path "$aqui\informe.xml") {
                [xml]$informe = Get-Content "$aqui\informe.xml"
                "resultado: $($informe.REPORT.OVERALL_RESULT)"
                foreach ($prueba in $informe.SelectNodes('//TEST')) {
                    $nota = $prueba.RESULT.InnerText
                    "[$nota] $($prueba.NAME) ($($prueba.OPTIONAL))"
                    if ($nota -notlike 'PASS*') { foreach ($aviso in $prueba.SelectNodes('MESSAGES/MESSAGE')) { "      $($aviso.TEXT)" } }
                }
            }
            break
        }
        & $sonda oscuro 1
        & $sonda flecha
        & $sonda tienda-ajustes "$aqui\video.mp4"
        Import-Module Appx -ErrorAction SilentlyContinue
        if (-not (Get-Module Appx)) { Import-Module Appx -UseWindowsPowerShell -WarningAction SilentlyContinue }
        Add-AppxPackage $paquete
        $app = Get-AppxPackage *Fluira*
        $app | Format-List PackageFullName, PackageFamilyName, InstallLocation, Status, SignatureKind | Out-Host
        $familia = $app.PackageFamilyName
        "LA FAMILIA: $familia, la de Partner Center: $($familia -ceq 'apu123hospi.Fluira_7z743wt3y2nvj')"
        "EL PROGRAMA: $((Get-Item "$($app.InstallLocation)\Fluira.exe").VersionInfo.FileVersion)"
        & $sonda logos $familia
        Start-Process ms-settings:; Start-Sleep 5 # Otra de las que van en un paquete, para ver su icono.
        if ($Parte -eq 'tienda-olas') {
            Altavoces
            Invoke-CommandInDesktopPackage -PackageFamilyName $familia -AppId Fluira -Command 'cmd.exe' -Args "/c `"`"$sonda`" olas `"$salida\fotos`" > `"$salida\prueba.txt`" 2>&1 & echo ya > `"$salida\fin.txt`"`"" -PreventBreakaway
            for ($i = 0; $i -lt 300 -and -not (Test-Path "$salida\fin.txt"); $i++) { Start-Sleep 1 }
            "tras $i s"; Get-Content "$salida\prueba.txt" | Out-Host
            break
        }
        function Dentro($nombre, $mas) {
            Invoke-CommandInDesktopPackage -PackageFamilyName $familia -AppId Fluira -Command $sonda -Args "tienda-dentro `"$salida\$nombre.txt`" $mas" -PreventBreakaway
            for ($i = 0; $i -lt 90; $i++) { if ((Test-Path "$salida\$nombre.txt") -and (Get-Content "$salida\$nombre.txt") -contains 'fin') { break }; Start-Sleep 1 }
            "---- $nombre, tras $i s"; Get-Content "$salida\$nombre.txt" | Out-Host
        }
        function Mira {
            & $sonda flecha
            "registro de fuera: prueba=$((Get-ItemProperty HKCU:\Software\FluiraPrueba -ErrorAction SilentlyContinue).a) velocidad=$((Get-ItemProperty 'HKCU:\Control Panel\Mouse').MouseSensitivity)"
            Get-ItemProperty "HKCU:\Software\Classes\Local Settings\Software\Microsoft\Windows\CurrentVersion\AppModel\SystemAppData\$familia\Fluira" -ErrorAction SilentlyContinue | Format-List State, UserEnabledStartupOnce | Out-Host
        }
        $prueba = Start-Process $sonda -ArgumentList 'tienda', "$salida\fotos", $familia -RedirectStandardOutput "$salida\prueba.txt" -NoNewWindow -PassThru
        if (-not $prueba.WaitForExit(200000)) { 'LA PRUEBA NO ACABA'; $prueba.Kill() }
        Get-Content "$salida\prueba.txt" | Out-Host
        Get-ChildItem "$env:LOCALAPPDATA\Packages\$familia" -Recurse -File -ErrorAction SilentlyContinue | Where-Object FullName -notlike '*\Cursores\*' | Select-Object -First 40 -ExpandProperty FullName | Out-Host
        Stop-Process -Name Fluira -Force -ErrorAction SilentlyContinue
        & $sonda avisos
        Dentro 'dentro-1' ''
        Mira
        Dentro 'dentro-2' 'ultima'
        Mira
        Stop-Process -Name Fluira -Force -ErrorAction SilentlyContinue
        Remove-AppxPackage $app.PackageFullName
        "quitado: $(-not (Get-AppxPackage *Fluira*)), queda su carpeta: $(Test-Path "$env:LOCALAPPDATA\Packages\$familia")"
    }
    { $_ -in 'botones', 'redes', 'nuevas', 'rondas', 'colgado', 'fondos', 'cristal', 'lupa', 'iconos', 'orden', 'olas', 'coste', 'discord' } {
        Efectos
        if ($Parte -eq 'olas') { Altavoces }
        & $sonda oscuro 1
        Start-Sleep 2
        $prueba = Start-Process $sonda -ArgumentList $Parte, "$salida\fotos" -RedirectStandardOutput "$salida\prueba.txt" -NoNewWindow -PassThru
        if (-not $prueba.WaitForExit(310000)) { 'LA PRUEBA NO ACABA'; $prueba.Kill() }
        Get-Content "$salida\prueba.txt" | Out-Host
    }
}
Sucesos
Hilos
# Las fotos y los informes, dentro del registro.
foreach ($archivo in Get-ChildItem $salida -Recurse -File | Where-Object { $_.Extension -in '.jpg', '.txt' -and $_.Length -lt 1500000 }) {
    "@@ARCHIVO $($archivo.FullName.Substring($salida.Length + 1).Replace('\', '/'))"
    $letras = [Convert]::ToBase64String([IO.File]::ReadAllBytes($archivo.FullName))
    for ($i = 0; $i -lt $letras.Length; $i += 6000) { '@@' + $letras.Substring($i, [Math]::Min(6000, $letras.Length - $i)) }
    '@@FIN'
}
exit 0
