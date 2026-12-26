# Pasa el antivirus de Windows a la versión anterior y a la publicada.
$ErrorActionPreference = 'Continue'
$mp = "$env:ProgramFiles\Windows Defender\MpCmdRun.exe"
function Corre($nombre, $con, $segundos) {
  $p = Start-Process $mp -ArgumentList $con -PassThru -NoNewWindow -RedirectStandardOutput "$env:TEMP\mp.txt"; $null = $p.Handle
  if ($p.WaitForExit($segundos * 1000)) { "RESULTADO $nombre sale con $($p.ExitCode)" } else { "RESULTADO $nombre NO ACABA"; Stop-Process -Id $p.Id -Force }
  Get-Content "$env:TEMP\mp.txt" | Select-Object -Last 14 | ForEach-Object { "  $_" }
}
Get-Date
Corre 'definiciones' '-SignatureUpdate -MMPC' 150
Get-MpComputerStatus | Format-List AMRunningMode, AntivirusEnabled, RealTimeProtectionEnabled, AntivirusSignatureVersion, AntivirusSignatureLastUpdated
$sitio = "$env:TEMP\mirar"; New-Item -ItemType Directory -Force $sitio | Out-Null
Copy-Item vieja\Fluira.exe "$sitio\anterior.exe"; Copy-Item nueva\Fluira.exe "$sitio\publicada.exe"
Set-Content "$sitio\eicar.txt" ('X5O!P%@AP[4\PZX54(P^)7CC)7}$' + 'EICAR-STANDARD-ANTIVIRUS-TEST-FILE!$H+H*') -NoNewline # La muestra de siempre para saber si el antivirus mira de verdad. No hace nada.
Corre 'eicar (tiene que avisar)' "-Scan -ScanType 3 -File $sitio\eicar.txt -DisableRemediation" 60
Corre 'anterior' "-Scan -ScanType 3 -File $sitio\anterior.exe -DisableRemediation" 90
Corre 'publicada' "-Scan -ScanType 3 -File $sitio\publicada.exe -DisableRemediation" 90
Get-Date
exit 0
