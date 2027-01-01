// Un fondo animado de mentira: se cuelga entre el fondo de Windows y los iconos, como Wallpaper Engine, y pinta franjas rosas y azules que se mueven.
using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Runtime.InteropServices;
using System.Windows.Forms;

public class Fondo : Control {
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern IntPtr FindWindow(string c, string n);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern IntPtr FindWindowEx(IntPtr p, IntPtr a, string c, string n);
    [DllImport("user32.dll")] static extern IntPtr SendMessageTimeout(IntPtr h, uint m, IntPtr w, IntPtr l, uint f, uint t, out IntPtr r);
    [DllImport("user32.dll")] static extern bool EnumWindows(Each e, IntPtr l);
    [DllImport("user32.dll")] static extern bool SetWindowPos(IntPtr h, IntPtr a, int x, int y, int w, int t, uint f);
    [DllImport("user32.dll")] static extern bool SetProcessDPIAware();
    [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
    [DllImport("user32.dll")] static extern bool ShowWindow(IntPtr h, int n);
    [DllImport("user32.dll")] static extern bool SetLayeredWindowAttributes(IntPtr h, uint c, byte a, uint f);
    [DllImport("user32.dll")] static extern bool SystemParametersInfo(uint a, uint b, IntPtr p, uint f);
    delegate bool Each(IntPtr h, IntPtr l);
    readonly IntPtr host; int step;

    Fondo(IntPtr host, IntPtr icons) {
        this.host = host;
        SetStyle(ControlStyles.AllPaintingInWmPaint | ControlStyles.UserPaint | ControlStyles.OptimizedDoubleBuffer, true);
        Bounds = Screen.PrimaryScreen.Bounds;
        CreateHandle();
        SetLayeredWindowAttributes(Handle, 0, 255, 2);
        SetWindowPos(Handle, icons, 0, 0, Width, Height, 0x50);
        ShowWindow(Handle, 8);
        Console.Error.WriteLine("fondo " + Handle + ", padre " + host + " a la vista " + IsWindowVisible(host) + ", iconos " + icons + ", a la vista " + IsWindowVisible(Handle));
        var t = new Timer { Interval = 33 }; t.Tick += delegate { step += 12; Invalidate(); }; t.Start();
    }

    // Hija desde el principio, y de las que Windows mezcla: en los nuevos, si no, no se ve.
    protected override CreateParams CreateParams { get { var p = base.CreateParams; p.Parent = host; p.Style = 0x50000000; p.ExStyle = 0x80000 | 0x8000000; return p; } }

    protected override void OnPaint(PaintEventArgs e) {
        using (var b = new LinearGradientBrush(new Rectangle(0, 0, 640, 640), Color.FromArgb(255, 20, 150), Color.FromArgb(0, 90, 255), 35f)) {
            b.WrapMode = WrapMode.TileFlipXY; b.TranslateTransform(step, 0); e.Graphics.FillRectangle(b, ClientRectangle);
        }
    }

    public static void Pinta() {
        SetProcessDPIAware();
        IntPtr r, desk = FindWindow("Progman", null), host = IntPtr.Zero, icons = IntPtr.Zero;
        // Con las animaciones apagadas, Windows no separa los iconos del fondo.
        SystemParametersInfo(0x1043, 0, (IntPtr)1, 0);
        SendMessageTimeout(desk, 0x052C, (IntPtr)0xD, IntPtr.Zero, 0, 1000, out r);
        SendMessageTimeout(desk, 0x052C, (IntPtr)0xD, (IntPtr)1, 0, 1000, out r);
        System.Threading.Thread.Sleep(1000);
        EnumWindows((h, l) => { if (FindWindowEx(h, IntPtr.Zero, "SHELLDLL_DefView", null) != IntPtr.Zero && h != desk) host = FindWindowEx(IntPtr.Zero, h, "WorkerW", null); return true; }, IntPtr.Zero);
        if (host == IntPtr.Zero) { host = desk; icons = FindWindowEx(desk, IntPtr.Zero, "SHELLDLL_DefView", null); }
        // Puede estar escondida, si Windows la acaba de crear.
        ShowWindow(host, 8);
        var fondo = new Fondo(host, icons);
        Application.Run();
        GC.KeepAlive(fondo);
    }
}
