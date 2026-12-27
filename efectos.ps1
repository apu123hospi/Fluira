# Solo para las máquinas de GitHub: enciende la transparencia y obliga a Windows a dibujarla sin tarjeta gráfica.
Set-ItemProperty HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize EnableTransparency 1
New-ItemProperty HKLM:\SOFTWARE\Microsoft\Windows\Dwm ForceEffectMode -Value 2 -PropertyType DWord -Force | Out-Null
Stop-Process -Name dwm -Force # Windows lo vuelve a abrir solo, ya con el ajuste.
Start-Sleep 5
Get-Process dwm | Out-Host

# Las pruebas del escritorio están hechas para una pantalla de 1920x1080, y estas máquinas arrancan con una de 1024x768 y sin animaciones.
Add-Type @'
using System;
using System.Runtime.InteropServices;

public static class Escritorio
{
    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    private struct Mode
    {
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string Device;
        public short Specification, Driver, Size, Extra;
        public int Fields, X, Y, Orientation, FixedOutput;
        public short Color, Duplex, YResolution, TTOption, Collate;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string Form;
        public short LogPixels;
        public int Bits, Width, Height, Flags, Frequency, IcmMethod, IcmIntent, MediaType, DitherType, Reserved1, Reserved2, PanningWidth, PanningHeight;
    }

    [DllImport("user32.dll", CharSet = CharSet.Unicode)] private static extern bool EnumDisplaySettingsW(string device, int index, ref Mode mode);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] private static extern int ChangeDisplaySettingsW(ref Mode mode, int flags);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] private static extern bool SystemParametersInfoW(uint action, uint number, IntPtr value, uint flags);

    [StructLayout(LayoutKind.Sequential)]
    private struct MouseKeys
    {
        public int Size, Flags, MostSpeed, TimeToMost, WithControl, Reserved1, Reserved2;
    }

    [DllImport("user32.dll", EntryPoint = "SystemParametersInfoW")] private static extern bool SetMouseKeys(uint action, int size, ref MouseKeys keys, uint flags);
    [DllImport("user32.dll")] private static extern void mouse_event(uint flags, int x, int y, uint data, IntPtr extra);

    [DllImport("user32.dll", CharSet = CharSet.Unicode)] private static extern IntPtr FindWindowW(string kind, string title);
    [DllImport("user32.dll")] private static extern bool PostMessageW(IntPtr window, uint message, IntPtr first, IntPtr second);

    /// <summary>Cierra las que lleven ese título. Pueden tardar en salir: se espera a que lleve tres segundos sin haber ninguna.</summary>
    public static string Cerrar(string title)
    {
        int closed = 0;
        for (int quiet = 0, tries = 0; quiet < 6 && tries < 40; tries++, quiet++)
        {
            IntPtr window = FindWindowW(null, title);
            if (window != IntPtr.Zero)
            {
                PostMessageW(window, 0x10, IntPtr.Zero, IntPtr.Zero);
                closed++;
                quiet = 0;
            }
            System.Threading.Thread.Sleep(500);
        }
        return title + ": " + closed + (FindWindowW(null, title) == IntPtr.Zero ? "" : ", y sigue ahí");
    }

    public static string Preparar(int width, int height)
    {
        // Sin ratón enchufado, Windows esconde el puntero. Con las teclas de ratón puestas, no.
        var keys = new MouseKeys { Size = Marshal.SizeOf(typeof(MouseKeys)), Flags = 1 | 2, MostSpeed = 80, TimeToMost = 1000 };
        SetMouseKeys(0x37, keys.Size, ref keys, 0);
        for (int i = 0; i < 4; i++)
        {
            mouse_event(1, i % 2 == 0 ? 3 : -3, 0, 0, IntPtr.Zero);
            System.Threading.Thread.Sleep(60);
        }

        var mode = new Mode { Size = (short)Marshal.SizeOf(typeof(Mode)) };
        EnumDisplaySettingsW(null, -1, ref mode);
        mode.Width = width;
        mode.Height = height;
        mode.Fields = 0x80000 | 0x100000;
        int changed = ChangeDisplaySettingsW(ref mode, 1);
        foreach (uint setting in new uint[] { 0x103F, 0x1043 }) SystemParametersInfoW(setting, 0, new IntPtr(1), 3); // Los efectos, y las animaciones dentro de las ventanas.
        EnumDisplaySettingsW(null, -1, ref mode);
        return "Pantalla: " + mode.Width + "x" + mode.Height + (changed == 0 ? "" : ", no se ha podido cambiar: " + changed);
    }
}
'@
[Escritorio]::Preparar(1920, 1080)

# Nada por medio: la ventana del propio programa que lanza todo esto tapa medio escritorio.
(New-Object -ComObject Shell.Application).MinimizeAll()
# Y el aviso de que el archivo de paginación es provisional, que sale en algunas y no se deja minimizar.
[Escritorio]::Cerrar('System Properties')
