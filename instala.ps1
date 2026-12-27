# El comando que se le da a quien instala, tal cual, en el PowerShell que trae Windows.
$viejo = "$env:USERPROFILE\Downloads\Fluira-main (1)\Fluira-main\Fluira"
New-Item -ItemType Directory -Force $viejo | Out-Null
Copy-Item "$PSScriptRoot\vieja\Fluira.exe" "$viejo\Fluira.exe"
Set-Content "$env:USERPROFILE\Downloads\Fluira-main.zip" 'x'
$run = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
if (-not (Test-Path $run)) { New-Item $run | Out-Null }
New-ItemProperty $run Fluira -Value "`"$viejo\Fluira.exe`" --segundo-plano" -Force | Out-Null
$p = Start-Process "$viejo\Fluira.exe" -ArgumentList '--segundo-plano' -PassThru
Start-Sleep 12
"antes: en marcha $(@(Get-Process Fluira -ErrorAction SilentlyContinue).Count), PowerShell $($PSVersionTable.PSVersion)"
$dice = Invoke-Expression (Get-Content "$PSScriptRoot\instala.txt" -Raw)
"DICE: $dice"
Start-Sleep 12
$nuevo = "$env:LOCALAPPDATA\Programs\Fluira\Fluira.exe"
"quedan en Descargas: $((Get-ChildItem "$env:USERPROFILE\Downloads" -Filter 'Fluira*' | ForEach-Object Name) -join ', ')"
"en la carpeta nueva: $((Get-ChildItem (Split-Path $nuevo) | ForEach-Object Name) -join ', ')"
"version: $((Get-Item $nuevo).VersionInfo.FileVersion)"
"en marcha: $((Get-Process Fluira -ErrorAction SilentlyContinue | ForEach-Object Path) -join ', ')"
"arranque: $((Get-ItemProperty $run).Fluira)"
"acceso directo: $(Test-Path ([Environment]::GetFolderPath('Desktop') + '\Fluira.lnk'))"
$registro = "$env:LOCALAPPDATA\Fluira\error.log"
"error.log: $(Test-Path $registro)"
Get-Process Fluira -ErrorAction SilentlyContinue | Stop-Process -Force
exit 0
