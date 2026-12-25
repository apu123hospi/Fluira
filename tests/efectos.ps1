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

    public static string Preparar(int width, int height)
    {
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
