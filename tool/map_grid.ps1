Add-Type -AssemblyName System.Drawing
$src=[System.Drawing.Image]::FromFile((Resolve-Path 'assets/map/countryside_adventure_map.jpg'))
$W=800; $H=[int]($src.Height*$W/$src.Width)
$bmp=New-Object System.Drawing.Bitmap ($W,$H)
$g=[System.Drawing.Graphics]::FromImage($bmp)
$g.InterpolationMode='HighQualityBicubic'
$g.DrawImage($src,0,0,$W,$H)
$pen=New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(160,255,0,0)),1
$font=New-Object System.Drawing.Font 'Arial',7
$brush=New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255,0,0,0))
for($i=0;$i -le 20;$i++){
  $x=[int]($W*$i/20); $y=[int]($H*$i/20)
  $g.DrawLine($pen,$x,0,$x,$H)
  $g.DrawString(("{0:0.00}" -f ($i/20)),$font,$brush,($x+2),2)
  if($i -le 20){ $g.DrawLine($pen,0,$y,$W,$y); $g.DrawString(("{0:0.00}" -f ($i/20)),$font,$brush,2,($y+1)) }
}
$bmp.Save('review/_grid_map.jpg',[System.Drawing.Imaging.ImageFormat]::Jpeg)
$g.Dispose(); $src.Dispose(); $bmp.Dispose()
