// Mira cada poco qué hay delante y qué ventanas de Fluira están por encima del juego, y lo apunta cuando cambia.
using System; using System.Collections.Generic; using System.Diagnostics; using System.Drawing; using System.IO; using System.Runtime.InteropServices; using System.Text; using System.Threading;
public class Vigia {
  delegate bool Each(IntPtr h, IntPtr l); [StructLayout(LayoutKind.Sequential)] public struct R { public int l, t, r, b; }
  [DllImport("user32.dll")] static extern bool EnumWindows(Each e, IntPtr l); [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h); [DllImport("user32.dll")] static extern bool IsIconic(IntPtr h);
  [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out int pid); [DllImport("user32.dll")] static extern bool GetWindowRect(IntPtr h, out R r); [DllImport("user32.dll")] static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] static extern int GetClassNameW(IntPtr h, [MarshalAs(UnmanagedType.LPWStr)] StringBuilder s, int n); [DllImport("user32.dll")] static extern int GetWindowTextW(IntPtr h, [MarshalAs(UnmanagedType.LPWStr)] StringBuilder s, int n);
  [DllImport("dwmapi.dll")] static extern int DwmGetWindowAttribute(IntPtr h, int a, out int v, int s); [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y); [DllImport("user32.dll")] static extern void mouse_event(int f, int x, int y, int d, IntPtr e);
  public static void Click(int x, int y) { SetCursorPos(x, y); Thread.Sleep(250); mouse_event(2, 0, 0, 0, IntPtr.Zero); Thread.Sleep(60); mouse_event(4, 0, 0, 0, IntPtr.Zero); Thread.Sleep(500); }
  [DllImport("user32.dll")] static extern void keybd_event(byte k, byte s, int f, IntPtr e);
  public static void Win() { keybd_event(0x5B, 0, 1, IntPtr.Zero); Thread.Sleep(80); keybd_event(0x5B, 0, 3, IntPtr.Zero); }
  [DllImport("kernel32.dll")] static extern bool SetProcessInformation(IntPtr p, int what, ref int v, int size);
  public static void Memory(int v) { SetProcessInformation(Process.GetCurrentProcess().Handle, 0, ref v, 4); }
  [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern IntPtr FindWindowW(string c, string t);
  [DllImport("user32.dll", EntryPoint="IsIconic")] public static extern bool Small(IntPtr h); [DllImport("user32.dll", EntryPoint="ShowWindow")] static extern bool Shw(IntPtr h, int n); public static void Hide(IntPtr h) { Shw(h, 6); }
  public static int[] Window(string c) { R r; GetWindowRect(FindWindowW(c, null), out r); return new[] { r.l, r.t, r.r - r.l, r.b - r.t }; }
  static string Name(IntPtr h) { int pid; GetWindowThreadProcessId(h, out pid); string p = "?"; try { p = Process.GetProcessById(pid).ProcessName; } catch {} var c = new StringBuilder(80); GetClassNameW(h, c, 80); var t = new StringBuilder(40); GetWindowTextW(h, t, 40); return p + "/" + c + "/" + t; }
  static volatile bool on; static Thread thread;
  public static void Start(string file) { on = true; thread = new Thread(() => Watch(file)); thread.IsBackground = true; thread.Start(); }
  public static void Stop() { on = false; thread.Join(2000); }
  static void Watch(string file) {
    var log = new StreamWriter(file); string last = "";
    while (on) {
      var mine = new HashSet<int>(); foreach (var p in Process.GetProcessesByName("Fluira")) mine.Add(p.Id);
      var games = new HashSet<int>(); foreach (var p in Process.GetProcessesByName("Juego")) games.Add(p.Id);
      var above = new List<string>(); bool found = false, small = false;
      EnumWindows((h, l) => {
        if (found || !IsWindowVisible(h)) return true;
        int pid; GetWindowThreadProcessId(h, out pid); R r; GetWindowRect(h, out r); int cloak; DwmGetWindowAttribute(h, 14, out cloak, 4);
        if (games.Contains(pid) && r.r - r.l > 600) { found = true; small = IsIconic(h); return true; }
        if (mine.Contains(pid) && cloak == 0 && r.r > r.l && r.b > r.t) above.Add(Name(h) + " " + (r.r - r.l) + "x" + (r.b - r.t) + " en " + r.l + "," + r.t);
        return true; }, IntPtr.Zero);
      string now = "delante " + Name(GetForegroundWindow()) + (found ? " | JUEGO" + (small ? " minimizado" : "") + (above.Count > 0 ? " TAPADO por: " + string.Join("; ", above) : " libre") : " | sin juego");
      if (now != last) { log.WriteLine(DateTime.Now.ToString("HH:mm:ss.fff") + " " + now); log.Flush(); last = now; }
      Thread.Sleep(15);
    }
    log.Close();
  }
}
