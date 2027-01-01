# La 5.3.0 publicada, sin tocar nada: ¿se pone sola la que hay en la página?
$sitio = "$env:USERPROFILE\Fluira"; $suyo = "$env:LOCALAPPDATA\Fluira 5"; New-Item -ItemType Directory -Force $sitio, $suyo | Out-Null
Copy-Item Publicada.exe "$sitio\Fluira.exe"; '{"seen":true,"welcomed":true,"live":true,"tongue":"Spanish"}' | Set-Content "$suyo\ajustes.json"
$quiere = (Invoke-RestMethod https://raw.githubusercontent.com/apu123hospi/Fluira/main/version.json).sha256; "en la página: $quiere"
Start-Process "$sitio\Fluira.exe" '--segundo-plano' -WorkingDirectory $sitio; $t = Get-Date; $va = $false
while (-not $va -and ((Get-Date) - $t).TotalMinutes -lt 11) { Start-Sleep 5; try { $va = (Get-FileHash "$sitio\Fluira.exe" -ErrorAction Stop).Hash -eq $quiere } catch {} }
if ($va) { "OK: se ha puesto sola a los $([int]((Get-Date) - $t).TotalSeconds) s" } else { 'FALLO: no se ha puesto' }
Start-Sleep 15; $p = @(Get-Process Fluira -ErrorAction SilentlyContinue); if ($p) { "OK: abierta, $($p[0].Path) $($p[0].MainModule.FileVersionInfo.FileVersion)" } else { 'FALLO: no está abierta'; $va = $false }
Get-MpThreatDetection | ForEach-Object { "DEFENDER: $($_.Resources)" }
Get-Content "$suyo\registro.txt" -Encoding UTF8 | Select-Object -Last 12
exit [int](-not $va)
