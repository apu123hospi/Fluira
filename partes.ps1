param([Parameter(Mandatory)] [string] $Exe, [string] $Modo = 'normal', [int] $Parte)
$ErrorActionPreference = 'Continue'
$mp = "$env:ProgramFiles\Windows Defender\MpCmdRun.exe"
$t0 = Get-Date
$pasos = [ordered]@{}
function Hora { '{0:HH:mm:ss.fff}' -f (Get-Date).ToUniversalTime() }
function Di($que) { Write-Host "[$(Hora)] $que" }
function Corre($nombre, $con, $segundos) {
    $p = Start-Process $mp -ArgumentList $con -PassThru -NoNewWindow -RedirectStandardOutput "$env:TEMP\mp.txt"; $null = $p.Handle
    $sale = if ($p.WaitForExit($segundos * 1000)) { $p.ExitCode } else { Stop-Process -Id $p.Id -Force; 'que no acaba' }
    Di "$nombre sale con $sale"
    Get-Content "$env:TEMP\mp.txt" | Select-Object -Last 8 | ForEach-Object { Write-Host "    $_" }
    $sale
}
function Estado($cuando) {
    $d = @(Get-MpThreatDetection -ErrorAction SilentlyContinue)
    $pasos[$cuando] = $d.Count
    Di "ESTADO tras «$cuando»: detecciones=$($d.Count) archivo=$(Test-Path -LiteralPath $script:suyo)"
}

$sitio = "$env:USERPROFILE\Downloads\Fluira"; $suyo = "$sitio\$(Split-Path $Exe -Leaf)"; $huella = (Get-FileHash $Exe).Hash; if (Test-Path t0.txt) { $t0 = [datetime](Get-Content t0.txt) } else { $t0.ToString("o") | Set-Content t0.txt }
switch ($Parte) {
1 {
Di "Modo $Modo, programa $Exe"
$so = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
Di "Windows: $($so.ProductName) $($so.DisplayVersion) $($so.CurrentBuild).$($so.UBR)"
(Get-MpPreference).ExclusionPath | Where-Object { $_ } | ForEach-Object { Remove-MpPreference -ExclusionPath $_ }
switch ($Modo) {
    'casa' { Set-MpPreference -MAPSReporting 2 -SubmitSamplesConsent 1 -CloudBlockLevel 0 -CloudExtendedTimeout 0 }       # Como viene un Windows de casa.
    'sin-nube' { Set-MpPreference -MAPSReporting 0 -SubmitSamplesConsent 2 -CloudBlockLevel 0 -CloudExtendedTimeout 0 }   # Solo lo que el Defender lleva dentro.
    default { Set-MpPreference -MAPSReporting 2 -SubmitSamplesConsent 3 -CloudBlockLevel 2 -CloudExtendedTimeout 50 }     # Como la prueba de siempre: lo más desconfiado.
}
Set-MpPreference -DisableBlockAtFirstSeen $false -DisableIOAVProtection $false -DisableBehaviorMonitoring $false -DisableScriptScanning $false -DisableArchiveScanning $false
Set-MpPreference -DisableRealtimeMonitoring $false
$null = Corre 'poner las definiciones al día' '-SignatureUpdate -MMPC' 150
Start-Sleep 10
Get-MpComputerStatus | Format-List AMRunningMode, AMProductVersion, AMServiceVersion, AMEngineVersion, AntivirusSignatureVersion, AntivirusSignatureLastUpdated, RealTimeProtectionEnabled, IoavProtectionEnabled, BehaviorMonitorEnabled, OnAccessProtectionEnabled, IsTamperProtected, SmartAppControlState | Out-String
Get-MpPreference | Format-List MAPSReporting, SubmitSamplesConsent, CloudBlockLevel, CloudExtendedTimeout, DisableBlockAtFirstSeen, DisableIOAVProtection, DisableBehaviorMonitoring, DisableRealtimeMonitoring, DisableScriptScanning, DisableArchiveScanning, PUAProtection, EnableNetworkProtection, AttackSurfaceReductionRules_Ids, AttackSurfaceReductionRules_Actions, ExclusionPath, ExclusionProcess, ExclusionExtension, DisablePrivacyMode, ScanAvgCPULoadFactor | Out-String
if ($Modo -ne 'sin-nube') { $null = Corre 'preguntar a la nube' '-ValidateMapsConnection' 60 }

}
2 {
$sitio = "$env:USERPROFILE\Downloads\Fluira"; New-Item -ItemType Directory -Force $sitio | Out-Null
$suyo = "$sitio\$(Split-Path $Exe -Leaf)"; $huella = (Get-FileHash $Exe).Hash
Copy-Item $Exe $suyo
Set-Content $suyo -Stream Zone.Identifier -Value "[ZoneTransfer]`r`nZoneId=3"
Di "Huella: $($huella.ToLowerInvariant())"
Start-Sleep 15
Estado 'copiarlo a Descargas'
$null = Corre 'mirar el archivo' "-Scan -ScanType 3 -File `"$suyo`" -DisableRemediation" 120
Estado 'mirarlo sin abrirlo'
}
3 {
Unblock-File $suyo
try {
    $antes = Get-Date
    $p = Start-Process $suyo '--comprobar' -PassThru -ErrorAction Stop; $null = $p.Handle
    if (-not $p.WaitForExit(90000)) { Stop-Process -Id $p.Id -Force; Di '--comprobar no acaba' } else { Di "--comprobar sale con $($p.ExitCode) en $([int]((Get-Date) - $antes).TotalMilliseconds) ms" }
} catch { Di "NO SE DEJA ABRIR (--comprobar): $_" }
Estado 'abrirlo un instante'
}
4 {
Start-Sleep 25
Estado '25 s después'
}
5 {
try {
    $p = Start-Process $suyo -PassThru -ErrorAction Stop
    foreach ($n in 1..6) { Start-Sleep 10; if ($p.HasExited) { Di "Se ha cerrado a los $($n * 10) s con $($p.ExitCode)"; break } }
    if (-not $p.HasExited) { Di 'Sigue abierta al minuto' }
} catch { Di "NO SE DEJA ABRIR (normal): $_" }
Estado 'tenerlo abierto un minuto'
}
6 {
Get-Process Fluira*, Vieja*, hola* -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Sleep 20
Estado 'final'

}
7 {
Di '--- Lo que dice que ha encontrado'
Get-MpThreatDetection -ErrorAction SilentlyContinue | Format-List * | Out-String -Width 400
Get-MpThreat -ErrorAction SilentlyContinue | Format-List * | Out-String -Width 400
Di '--- Sucesos del Defender desde que empieza la prueba'
$sucesos = Get-WinEvent -FilterHashtable @{ LogName = 'Microsoft-Windows-Windows Defender/Operational'; StartTime = $t0 } -ErrorAction SilentlyContinue | Where-Object { $_.Id -notin 5007, 1150, 1151 } | Sort-Object TimeCreated
foreach ($s in $sucesos) {
    $texto = ($s.Message -replace '\s+', ' '); if ($texto.Length -gt 1800) { $texto = $texto.Substring(0, 1800) }
    Write-Host ("[{0:HH:mm:ss.fff}] suceso {1}: {2}" -f $s.TimeCreated.ToUniversalTime(), $s.Id, $texto)
}
$sucesos | Where-Object { $_.Id -in 1006, 1015, 1116, 2010, 2050 } | Select-Object -First 3 | ForEach-Object { Write-Host "XML $($_.Id): $($_.ToXml())" }

}
8 {
$sucesos = Get-WinEvent -FilterHashtable @{ LogName = 'Microsoft-Windows-Windows Defender/Operational'; StartTime = $t0 } -ErrorAction SilentlyContinue | Where-Object { $_.Id -notin 5007, 1150, 1151 } | Sort-Object TimeCreated
Di '--- El cuaderno del Defender (MPLog)'
New-Item -ItemType Directory -Force mplog | Out-Null
$clave = 'Fluira|hola\.exe|Bearfoos|SDN|lowfi|DETECTION|[Dd]ynamic|sigseq|sigsha|FASTPATH|[Ff]ast[Pp]ath|[Vv]erdict|BAFS|[Ff]irst ?[Ss]een|[Ss]ample|[Ss]ubmi|[Cc]loud|MAPS|[Bb]lock|[Qq]uarant|[Rr]emediat|[Tt]hreat|Behavior|\bBM\b|IOAV|Lua|ML|[Mm]odel|[Ss]us|[Hh]euris|[Ee]mulat'
foreach ($f in Get-ChildItem "$env:ProgramData\Microsoft\Windows Defender\Support\MPLog-*.log" -ErrorAction SilentlyContinue) {
    Copy-Item $f.FullName mplog -ErrorAction SilentlyContinue
    $lineas = @(Get-Content -LiteralPath $f.FullName -Encoding Unicode -ErrorAction SilentlyContinue)
    Di "$($f.Name): $($lineas.Count) líneas"
    $dentro = $false; $dichas = 0
    foreach ($l in $lineas) {
        if (-not $dentro -and $l -match '^(\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d)') { if ([datetime]::Parse($Matches[1], [cultureinfo]::InvariantCulture, 'AssumeUniversal, AdjustToUniversal') -ge $t0.ToUniversalTime().AddSeconds(-5)) { $dentro = $true } }
        if ($dentro -and $l -match $clave -and $l -notmatch 'MsMpEng|svchost|RunnerService|Runner\.Worker|provjobd|hosted-compute') {
            if ($l.Length -gt 900) { $l = $l.Substring(0, 900) }
            Write-Host "  $l"; $dichas++
            if ($dichas -ge 450) { Write-Host '  (hay más: va entero en el adjunto)'; break }
        }
    }
}
$sucesos | ForEach-Object { "[{0:o}] {1}`r`n{2}`r`n" -f $_.TimeCreated.ToUniversalTime(), $_.Id, $_.Message } | Set-Content mplog\sucesos.txt
}
}
exit 0
