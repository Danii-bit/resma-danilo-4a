param([string]$In,[string]$Out,[int]$X,[int]$Y,[int]$W,[int]$H,[double]$Zoom=1.0)
Add-Type -AssemblyName System.Drawing
$i=[System.Drawing.Image]::FromFile((Resolve-Path $In))
$n=New-Object System.Drawing.Bitmap ([int]($W*$Zoom)),([int]($H*$Zoom))
$g=[System.Drawing.Graphics]::FromImage($n)
$g.PixelOffsetMode='HighQuality'
$g.InterpolationMode='NearestNeighbor'
$g.DrawImage($i,(New-Object System.Drawing.Rectangle(0,0,[int]($W*$Zoom),[int]($H*$Zoom))),(New-Object System.Drawing.Rectangle($X,$Y,$W,$H)),[System.Drawing.GraphicsUnit]::Pixel)
$n.Save($Out,[System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $i.Dispose(); $n.Dispose()
Write-Output "wrote $Out"
