Add-Type -AssemblyName System.Drawing
$b=[System.Drawing.Bitmap]::FromFile((Resolve-Path 'assets/map/countryside_adventure_map.jpg'))
$W=$b.Width; $H=$b.Height
function IsTan($c){ return ($c.R -ge 240 -and $c.G -ge 190 -and $c.G -le 245 -and $c.B -ge 105 -and $c.B -le 180) }
$seeds = @(
  @(0.217,0.236), @(0.774,0.252),
  @(0.264,0.412), @(0.731,0.434),
  @(0.243,0.619), @(0.743,0.633),
  @(0.266,0.819), @(0.740,0.827)
)
$n=1
foreach($s in $seeds){
  $x0=[int]($s[0]*$W); $y0=[int]($s[1]*$H)
  $sx=0.0; $sy=0.0; $cnt=0
  $minX=99999; $maxX=-1; $minY=99999; $maxY=-1
  for($y=$y0-80; $y -le $y0+80; $y++){
    for($x=$x0-150; $x -le $x0+150; $x++){
      if($x -lt 31 -or $x -ge $W-31 -or $y -lt 31 -or $y -ge $H-31){ continue }
      if((IsTan $b.GetPixel($x,$y)) -and (IsTan $b.GetPixel($x,($y-28))) -and (IsTan $b.GetPixel($x,($y+28)))){
        $sx+=$x; $sy+=$y; $cnt++
        if($x -lt $minX){$minX=$x}; if($x -gt $maxX){$maxX=$x}
        if($y -lt $minY){$minY=$y}; if($y -gt $maxY){$maxY=$y}
      }
    }
  }
  if($cnt -eq 0){ Write-Output ("{0}: no pixels" -f $n); $n++; continue }
  $cx=$sx/$cnt; $cy=$sy/$cnt
  Write-Output ("{0}: center=({1:0.000},{2:0.000}) px=({3:0},{4:0}) bboxX={5}-{6} bboxY={7}-{8} n={9}" -f $n,($cx/$W),($cy/$H),[int]$cx,[int]$cy,$minX,$maxX,$minY,$maxY,$cnt)
  $n++
}
$b.Dispose()
