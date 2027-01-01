# Abre el programa como la primera vez, lo deja un rato y lo cierra. Si Windows se queda parado, se ve en qué paso.
param([string] $Exe, [int] $Segundos = 40)
$suyo = "$env:LOCALAPPDATA\Fluira 5"; Remove-Item $suyo -Recurse -Force -ErrorAction SilentlyContinue
$p = Start-Process "./$Exe" -PassThru
for ($i = 0; $i -lt $Segundos; $i += 5) {
    Start-Sleep 5; $p.Refresh()
    $c = (Get-CimInstance Win32_PerfFormattedData_PerfOS_Processor -Filter "Name='_Total'").PercentProcessorTime
    "{0:HH:mm:ss} cpu {1} %  suya {2:n1} s  memoria {3} MB  libre {4} MB  hilos {5}  manejadores {6}" -f (Get-Date), $c, $p.TotalProcessorTime.TotalSeconds, [int]($p.WorkingSet64 / 1MB), [int]((Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory / 1KB), $p.Threads.Count, $p.HandleCount
}
Get-Content "$suyo\registro.txt" -Encoding UTF8 -ErrorAction SilentlyContinue | Select-Object -Last 6
Get-Process ([IO.Path]::GetFileNameWithoutExtension($Exe)) -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Sleep 4; exit 0
