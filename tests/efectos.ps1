# Solo para las máquinas de GitHub: enciende la transparencia y obliga a Windows a dibujarla sin tarjeta gráfica.
Set-ItemProperty HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize EnableTransparency 1
New-ItemProperty HKLM:\SOFTWARE\Microsoft\Windows\Dwm ForceEffectMode -Value 2 -PropertyType DWord -Force | Out-Null
Stop-Process -Name dwm -Force # Windows lo vuelve a abrir solo, ya con el ajuste.
Start-Sleep 5
Get-Process dwm | Out-Host
