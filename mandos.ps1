param([string] $Parte)
$ErrorActionPreference = 'Continue'
$ProgressPreference = 'SilentlyContinue'
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$aqui = $PSScriptRoot; $salida = "$aqui\salida"; New-Item -ItemType Directory -Force $salida | Out-Null
$sonda = "$aqui\Fluira.Tests.exe"
# El instalador nuevo no admite Windows Server 2022; el de antes, sí.
$cual = if ((Get-CimInstance Win32_OperatingSystem).BuildNumber -lt 26000) { @('--version', '1.17.333') } else { @() }
choco install vigembus -y --no-progress @cual 2>&1 | Select-Object -Last 4
Get-PnpDevice -FriendlyName '*Virtual*Gamepad*' -ErrorAction SilentlyContinue | Format-Table FriendlyName, Status | Out-Host
# A Windows Server le falta el controlador de los mandos de Xbox, que los demás Windows traen de fábrica: el de Microsoft, de su catálogo.
"de fábrica: $(Test-Path C:\Windows\INF\xusb22.inf)"
try {
    $pagina = (Invoke-WebRequest 'https://www.catalog.update.microsoft.com/Search.aspx?q=VID_045E%26PID_028E' -UseBasicParsing).Content
    $ids = [regex]::Matches($pagina, "goToDetails\(&quot;([0-9a-f-]{36})|goToDetails\(""([0-9a-f-]{36})") | ForEach-Object { $_.Groups[1].Value + $_.Groups[2].Value } | Select-Object -Unique
    "en el catálogo: $($ids.Count)"
    $n = 0
    foreach ($id in $ids | Select-Object -First 4) {
        $cuerpo = @{ updateIDs = "[{""size"":0,""languages"":"""",""uidInfo"":""$id"",""updateID"":""$id""}]" }
        $datos = (Invoke-WebRequest 'https://www.catalog.update.microsoft.com/DownloadDialog.aspx' -Method Post -Body $cuerpo -UseBasicParsing).Content
        foreach ($cab in [regex]::Matches($datos, "https?://[^'""]+\.cab") | ForEach-Object Value | Select-Object -Unique -First 1) {
            $n++; $hueco = "$env:TEMP\xbox$n"; New-Item -ItemType Directory -Force $hueco | Out-Null
            Invoke-WebRequest $cab -OutFile "$hueco.cab" -UseBasicParsing
            expand.exe "$hueco.cab" -F:* $hueco | Out-Null
            "$n $cab"; Get-ChildItem $hueco -Recurse -Filter *.inf | ForEach-Object { $_.Name; (pnputil /add-driver $_.FullName /install | Select-Object -Last 4) -join ' | ' }
        }
    }
} catch { "sin catálogo: $_" }
& $sonda pantalla 1600 900
& $sonda esconde
& $sonda $Parte $salida
Get-PnpDevice -ErrorAction SilentlyContinue | Where-Object { $_.FriendlyName -match 'Xbox|360|gamepad|game controller' } | Format-Table FriendlyName, Status, Problem | Out-Host
exit 0
