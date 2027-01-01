# Una ventana verde, al fondo de todas.
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
$f = New-Object System.Windows.Forms.Form; $f.BackColor = [System.Drawing.Color]::Lime; $f.StartPosition = 'Manual'
$f.Bounds = New-Object System.Drawing.Rectangle 100, 60, 1700, 880; $f.ShowInTaskbar = $false
[System.Windows.Forms.Application]::Run($f)
