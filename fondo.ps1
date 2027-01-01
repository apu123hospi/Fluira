# El fondo de mentira va dentro de PowerShell: a un programa que no dice ser de Windows 8 o más, Windows no le deja mezclar ventanas hijas.
Add-Type -TypeDefinition (Get-Content "$PSScriptRoot\fondo.cs" -Raw) -ReferencedAssemblies System.Windows.Forms, System.Drawing
[Fondo]::Pinta()
