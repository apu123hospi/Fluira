param([string] $Lengua)
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$aqui = $PSScriptRoot; $salida = "$aqui\salida"; New-Item -ItemType Directory -Force $salida | Out-Null
$s = "$aqui\sonda\Fluira.Tests.exe"; & "$aqui\efectos.ps1" | Out-Null; & $s pantalla 1600 900; & $s esconde; & $s oscuro 1
if ($Lengua -eq 'es') {
  try { Install-Language es-ES -ExcludeFeatures -ErrorAction Stop | Out-Host } catch { "sin idioma: $_" }
  Set-WinUserLanguageList -LanguageList es-ES, en-US -Force -WarningAction SilentlyContinue
  Set-WinUILanguageOverride -Language es-ES; Set-Culture es-ES
  New-ItemProperty 'HKCU:\Control Panel\Desktop' PreferredUILanguages -PropertyType MultiString -Value 'es-ES' -Force | Out-Null
  Stop-Process -Name explorer, StartMenuExperienceHost, SearchHost, ShellExperienceHost, ShellHost, RuntimeBroker -Force -ErrorAction SilentlyContinue
  Start-Sleep 9; & $s esconde
}
Stop-Process -Name SystemPropertiesPerformance, SystemPropertiesAdvanced -Force -ErrorAction SilentlyContinue
Start-Sleep 2; & $s cristales $salida "$aqui\retratos" $Lengua
