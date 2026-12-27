# Lo que hacía la versión de antes al cerrar mientras escribe, y lo que hace la nueva. En Windows PowerShell, que usa el mismo .NET que Fluira.
Add-Type -TypeDefinition @"
using System; using System.Collections.Generic; using System.Diagnostics; using System.IO; using System.Text; using System.Threading; using System.Threading.Tasks;
public static class Choque {
  public static string Prueba(int veces, bool turnos) {
    var fallos = new Dictionary<string,int>();
    for (int i = 0; i < veces; i++) {
      var p = new Process { StartInfo = new ProcessStartInfo("findstr.exe", "zzz") { UseShellExecute = false, CreateNoWindow = true, RedirectStandardInput = true, RedirectStandardOutput = true } };
      p.Start(); p.BeginOutputReadLine();
      var to = new StreamWriter(p.StandardInput.BaseStream, new UTF8Encoding(false)) { AutoFlush = true };
      var turno = new object(); bool cerrado = false; string linea = new string('x', 60000 + (i * 7919) % 90000);
      Action escribe = () => { for (int k = 0; k < 6; k++) { if (turnos) lock (turno) { if (cerrado) return; to.WriteLine(linea); } else to.WriteLine(linea); } };
      Action cierra = () => { Thread.SpinWait((i * 104729) % 40000); if (turnos) lock (turno) { cerrado = true; to.Dispose(); } else to.Dispose(); };
      var a = Task.Run(escribe); var b = Task.Run(cierra);
      foreach (var t in new[] { a, b }) try { t.Wait(); } catch (AggregateException e) { var x = e.InnerException; if (x is IOException || x is ObjectDisposedException) continue; string m = x.GetType().Name + ": " + x.Message; int n; fallos.TryGetValue(m, out n); fallos[m] = n + 1; }
      if (!p.WaitForExit(3000)) p.Kill(); p.Dispose();
    }
    if (fallos.Count == 0) return "ninguno";
    var s = new StringBuilder(); foreach (var f in fallos) s.AppendLine(f.Value + " x " + f.Key); return s.ToString();
  }
}
"@
$fin = (Get-Date).AddSeconds(40); $n = 0; $visto = @{}
while ((Get-Date) -lt $fin) { $n += 200; foreach ($l in [Choque]::Prueba(200, $false) -split "`n") { if ($l.Trim() -match '^\d+ x (.*)$') { $visto[$Matches[1]]++ } } }
"ANTES (sin turnos), $n veces:"; $visto.Keys
"AHORA (con turnos), $n veces: " + [Choque]::Prueba($n, $true)
