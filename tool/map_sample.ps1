Add-Type -AssemblyName System.Drawing
$i=[System.Drawing.Bitmap]::FromFile((Resolve-Path 'assets/map/countryside_adventure_map.jpg'))
function P($x,$y){ $c=$i.GetPixel([int]$x,[int]$y); return ("({0},{1}) {2},{3},{4}" -f [int]$x,[int]$y,$c.R,$c.G,$c.B) }
Write-Output "platform1 fill:"; P 205 410; P 190 400; P 215 420
Write-Output "platform2 fill:"; P 725 435; P 700 430
Write-Output "road:"; P 470 518; P 376 602; P 520 900; P 300 1000
Write-Output "grass:"; P 470 700; P 60 900
$i.Dispose()
