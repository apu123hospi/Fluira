// Un juego de mentira que hace lo que hacen los de verdad al abrirse, y apunta lo que le pasa en juego.txt, a su lado.
//   Juego.exe borde|exclusivo ANCHO ALTO SEGUNDOS
using System; using System.Drawing; using System.IO; using System.Runtime.InteropServices; using System.Threading; using System.Windows.Forms;
class Juego : Form {
  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Ansi)] public struct DEVMODE { [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string n; public short a, b, size, extra; public int fields, x, y, o, fix; public short c, d, e, f, g; [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string form; public short log; public int bpp, w, h, flags, hz, i, j, k, l, m, p, q, r; }
  [DllImport("user32.dll", CharSet = CharSet.Ansi)] static extern bool EnumDisplaySettingsA(string d, int i, ref DEVMODE m);
  [DllImport("user32.dll", CharSet = CharSet.Ansi)] static extern int ChangeDisplaySettingsA(ref DEVMODE m, int f);
  [DllImport("user32.dll", CharSet = CharSet.Ansi)] static extern int ChangeDisplaySettingsA(IntPtr m, int f);
  [DllImport("kernel32.dll")] static extern bool GetProcessInformation(IntPtr p, int what, ref int into, int size);
  [DllImport("kernel32.dll")] static extern IntPtr GetCurrentProcess();
  [DllImport("user32.dll")] static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] static extern bool SetProcessDPIAware();
  [StructLayout(LayoutKind.Sequential)] struct DESC { public int w, h, num, den, format, scan, scaling, count, quality, usage, buffers; public IntPtr window; public int windowed, effect, flags; }
  [DllImport("d3d11.dll")] static extern int D3D11CreateDeviceAndSwapChain(IntPtr a, int type, IntPtr s, int flags, IntPtr l, int n, int sdk, ref DESC d, out IntPtr chain, out IntPtr device, IntPtr level, out IntPtr context);
  delegate int Set(IntPtr c, int on, IntPtr o); delegate int Get(IntPtr c, out int on, IntPtr o); delegate int Pres(IntPtr c, int i, int f);
  static T At<T>(IntPtr c, int n) { return (T)(object)Marshal.GetDelegateForFunctionPointer(Marshal.ReadIntPtr(Marshal.ReadIntPtr(c), n * IntPtr.Size), typeof(T)); }
  static StreamWriter log; static DateTime born = DateTime.Now;
  static void Say(string t) { lock (log) { log.WriteLine(DateTime.Now.ToString("HH:mm:ss.fff") + " " + t); log.Flush(); } }
  bool exclusive; IntPtr chain; int was = -1;
  protected override void WndProc(ref Message m) {
    if (m.Msg == 0x1C) Say(m.WParam == IntPtr.Zero ? "PIERDE el foco" : "tiene el foco");
    if (m.Msg == 0x7E) Say("cambia la pantalla: " + (m.LParam.ToInt64() & 0xFFFF) + " x " + (m.LParam.ToInt64() >> 16));
    if (m.Msg == 0x05 && m.WParam.ToInt64() == 1) Say("MINIMIZADO");
    base.WndProc(ref m);
  }
  [STAThread] static void Main(string[] a) {
    SetProcessDPIAware();
    log = new StreamWriter(Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "juego.txt"), true);
    int memory = -1; GetProcessInformation(GetCurrentProcess(), 0, ref memory, 4);
    Say("empieza: " + string.Join(" ", a) + "; carpeta " + Environment.CurrentDirectory + "; prioridad " + System.Diagnostics.Process.GetCurrentProcess().PriorityClass + "; memoria " + memory + " (lo normal es 5); pantalla " + Screen.PrimaryScreen.Bounds.Size);
    int w = int.Parse(a[1]), h = int.Parse(a[2]), s = int.Parse(a[3]);
    // La pantalla de carga: una ventana pequeña que se quita, y un momento sin ninguna.
    var load = new Form { FormBorderStyle = FormBorderStyle.None, StartPosition = FormStartPosition.CenterScreen, Size = new Size(500, 300), BackColor = Color.DarkRed, Text = "Cargando" };
    load.Show(); Wait(1500); load.Close(); Wait(300);
    var g = new Juego { exclusive = a[0] == "exclusivo", FormBorderStyle = FormBorderStyle.None, StartPosition = FormStartPosition.Manual, BackColor = Color.DarkBlue, Text = "Juego de mentira", Bounds = Screen.PrimaryScreen.Bounds };
    g.Show(); SetForegroundWindow(g.Handle); Wait(400);
    if (g.exclusive) g.Take(w, h);
    else if (w > 0) {
      var m = new DEVMODE(); m.size = (short)Marshal.SizeOf(m); EnumDisplaySettingsA(null, -1, ref m); m.w = w; m.h = h; m.fields = 0x180000;
      Say("pide " + w + " x " + h + ": " + ChangeDisplaySettingsA(ref m, 4));
      g.Bounds = new Rectangle(0, 0, w, h);
    }
    var end = DateTime.Now.AddSeconds(s); var half = DateTime.Now.AddSeconds(s / 2.0); bool stolen = false;
    while (DateTime.Now < end) {
      g.Draw(); Wait(16);
      if (!stolen && DateTime.Now > half) {
        stolen = true;
        // Una ventanita que le quita el foco un instante, como las de los lanzadores y los avisos de Windows.
        Say("sale una ventanita 120 ms");
        var small = new Form { FormBorderStyle = FormBorderStyle.FixedDialog, StartPosition = FormStartPosition.CenterScreen, Size = new Size(260, 120), Text = "Actualizando", TopMost = true };
        small.Show(); small.Activate(); Wait(120); small.Close(); SetForegroundWindow(g.Handle);
      }
    }
    if (g.exclusive && g.chain != IntPtr.Zero) At<Set>(g.chain, 10)(g.chain, 0, IntPtr.Zero);
    if (!g.exclusive && w > 0) ChangeDisplaySettingsA(IntPtr.Zero, 0);
    Say("se cierra");
  }
  void Take(int w, int h) {
    var d = new DESC { w = w, h = h, format = 28, count = 1, usage = 0x20, buffers = 2, window = Handle, windowed = 1, effect = 4, flags = 2 };
    IntPtr device, context; int r = 0;
    foreach (int type in new[] { 1, 5 }) { r = D3D11CreateDeviceAndSwapChain(IntPtr.Zero, type, IntPtr.Zero, 0, IntPtr.Zero, 0, 7, ref d, out chain, out device, IntPtr.Zero, out context); if (r == 0) { Say("tarjeta " + type); break; } }
    if (r != 0) { Say("sin Direct3D: " + r.ToString("X")); return; }
    Say("pantalla para él solo: " + At<Set>(chain, 10)(chain, 1, IntPtr.Zero).ToString("X"));
    Say("nuevo tamaño: " + At<Resize>(chain, 13)(chain, 0, 0, 0, 0, 2).ToString("X"));
  }
  delegate int Resize(IntPtr c, int n, int w, int h, int f, int g);
  void Draw() {
    if (chain == IntPtr.Zero) return;
    int on; At<Get>(chain, 11)(chain, out on, IntPtr.Zero);
    if (on != was) { Say(on == 1 ? "tiene la pantalla para él" : "NO tiene la pantalla para él"); was = on; }
    int r = At<Pres>(chain, 8)(chain, 0, 0); if (r < 0) { Say("no puede pintar: " + r.ToString("X")); chain = IntPtr.Zero; }
  }
  static void Wait(int ms) { var t = DateTime.Now.AddMilliseconds(ms); do { Application.DoEvents(); Thread.Sleep(5); } while (DateTime.Now < t); }
}
