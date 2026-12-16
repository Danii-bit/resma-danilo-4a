param([string]$In,[string]$Out,[int]$W=430)
Add-Type -AssemblyName System.Drawing
$i=[System.Drawing.Image]::FromFile((Resolve-Path $In))
$h=[int]($i.Height*$W/$i.Width)
$n=New-Object System.Drawing.Bitmap ($W,$h)
$g=[System.Drawing.Graphics]::FromImage($n)
$g.InterpolationMode='HighQualityBicubic'
$g.DrawImage($i,0,0,$W,$h)
$n.Save($Out,[System.Drawing.Imaging.ImageFormat]::Jpeg)
$g.Dispose(); $i.Dispose(); $n.Dispose()
Write-Output "wrote $Out"
