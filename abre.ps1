# Abre el programa ese rato, mirando cada dos segundos lo que gasta y si hay red.
param([string] $Parte, [int] $Rato)
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$a = "$env:USERPROFILE\Downloads\Fluira\Fluira.exe"
if ($Parte -like '*control') { $a = "$env:windir\System32\charmap.exe" }
if (-not (Test-Path $a)) { 'YA NO ESTA'; [Environment]::Exit(0) }
$como = New-Object Diagnostics.ProcessStartInfo $a; $como.UseShellExecute = $false
$p = [Diagnostics.Process]::Start($como); $antes = 0; $reloj = [Diagnostics.Stopwatch]::StartNew()
while ($reloj.Elapsed.TotalSeconds -lt $Rato -and -not $p.HasExited) {
  Start-Sleep 2; $p.Refresh()
  $todo = (Get-Process | Sort-Object CPU -Descending | Select-Object -First 4 | ForEach-Object { "$($_.ProcessName) $([int]$_.CPU)" }) -join ', '
  "{0,3:0} s  suyo {1:0.0} s de procesador, {2:0} MB, hilos {3}; en total {4}; red {5}" -f $reloj.Elapsed.TotalSeconds, $p.TotalProcessorTime.TotalSeconds, ($p.PrivateMemorySize64 / 1MB), $p.Threads.Count, $todo, (Test-Connection 1.1.1.1 -Count 1 -TimeoutSeconds 1 -Quiet)
}
if ($p.HasExited) { "SE HA CERRADO con $($p.ExitCode)" } else { $null = $p.CloseMainWindow(); Start-Sleep 1; if (-not $p.HasExited) { Stop-Process -Id $p.Id -Force } }
Get-Process Fluira -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
[Environment]::Exit(0)
