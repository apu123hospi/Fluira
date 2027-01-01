// Un fondo animado de mentira: se cuelga entre el fondo de Windows y los iconos, como Wallpaper Engine, y pinta franjas rosas y azules que se mueven.
using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Runtime.InteropServices;
using System.Windows.Forms;

public class Fondo : Form {
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern IntPtr FindWindow(string c, string n);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern IntPtr FindWindowEx(IntPtr p, IntPtr a, string c, string n);
    [DllImport("user32.dll")] static extern IntPtr SendMessageTimeout(IntPtr h, uint m, IntPtr w, IntPtr l, uint f, uint t, out IntPtr r);
    [DllImport("user32.dll")] static extern IntPtr SetParent(IntPtr h, IntPtr p);
    [DllImport("user32.dll")] static extern bool EnumWindows(Each e, IntPtr l);
    [DllImport("user32.dll")] static extern bool SetWindowPos(IntPtr h, IntPtr a, int x, int y, int w, int t, uint f);
    [DllImport("user32.dll")] static extern bool SetProcessDPIAware();
    [DllImport("user32.dll")] static extern int GetWindowLong(IntPtr h, int i);
    [DllImport("user32.dll")] static extern int SetWindowLong(IntPtr h, int i, int v);
    [DllImport("user32.dll")] static extern bool SetLayeredWindowAttributes(IntPtr h, uint c, byte a, uint f);
    [DllImport("user32.dll")] static extern bool SystemParametersInfo(uint a, uint b, IntPtr p, uint f);
    protected override bool ShowWithoutActivation { get { return true; } }
    delegate bool Each(IntPtr h, IntPtr l);
    int step; readonly bool moves;

    Fondo(bool moves) {
        this.moves = moves;
        FormBorderStyle = FormBorderStyle.None; ShowInTaskbar = false; StartPosition = FormStartPosition.Manual; DoubleBuffered = true;
        Bounds = Screen.PrimaryScreen.Bounds;
        var t = new Timer { Interval = 33 }; t.Tick += delegate { if (this.moves) { step += 12; Invalidate(); } }; t.Start();
    }

    protected override void OnPaint(PaintEventArgs e) {
        using (var b = new LinearGradientBrush(new Rectangle(0, 0, 640, 640), Color.FromArgb(255, 20, 150), Color.FromArgb(0, 90, 255), 35f)) {
            b.WrapMode = WrapMode.TileFlipXY; b.TranslateTransform(step, 0); e.Graphics.FillRectangle(b, ClientRectangle);
        }
    }

    protected override void OnShown(EventArgs e) {
        base.OnShown(e);
        IntPtr r, desk = FindWindow("Progman", null), host = IntPtr.Zero, icons = IntPtr.Zero;
        // Con las animaciones apagadas, Windows no separa los iconos del fondo.
        SystemParametersInfo(0x1043, 0, (IntPtr)1, 0);
        SendMessageTimeout(desk, 0x052C, (IntPtr)0xD, IntPtr.Zero, 0, 1000, out r);
        SendMessageTimeout(desk, 0x052C, (IntPtr)0xD, (IntPtr)1, 0, 1000, out r);
        System.Threading.Thread.Sleep(1000);
        EnumWindows((h, l) => { if (FindWindowEx(h, IntPtr.Zero, "SHELLDLL_DefView", null) != IntPtr.Zero && h != desk) host = FindWindowEx(IntPtr.Zero, h, "WorkerW", null); return true; }, IntPtr.Zero);
        if (host == IntPtr.Zero) { host = desk; icons = FindWindowEx(desk, IntPtr.Zero, "SHELLDLL_DefView", null); }
        // Hija de verdad, y de las que Windows mezcla: en los nuevos, si no, no se ve.
        SetWindowLong(Handle, -16, (GetWindowLong(Handle, -16) & ~unchecked((int)0x80000000)) | 0x40000000);
        SetWindowLong(Handle, -20, GetWindowLong(Handle, -20) | 0x80000 | 0x8000000);
        SetLayeredWindowAttributes(Handle, 0, 255, 2);
        SetParent(Handle, host);
        var z = Screen.PrimaryScreen.Bounds;
        SetWindowPos(Handle, icons, 0, 0, z.Width, z.Height, 0x50);
        Console.Error.WriteLine("padre " + host + ", iconos " + icons + ", escritorio " + desk + ", error " + Marshal.GetLastWin32Error());
    }

    public static void Pinta() { SetProcessDPIAware(); Application.Run(new Fondo(true)); }
}
