Add-Type -AssemblyName System.Drawing
$b=[System.Drawing.Bitmap]::FromFile((Resolve-Path 'assets/map/countryside_adventure_map.jpg'))
$W=$b.Width; $H=$b.Height
function IsTan($c){ return ($c.R -ge 240 -and $c.G -ge 190 -and $c.G -le 240 -and $c.B -ge 110 -and $c.B -le 178) }

$seeds = @(
  @(0.218,0.245), @(0.770,0.260),
  @(0.255,0.432), @(0.722,0.445),
  @(0.230,0.615), @(0.718,0.625),
  @(0.235,0.800), @(0.703,0.810)
)
$n=1
foreach($s in $seeds){
  $x0=[int]($s[0]*$W); $y0=[int]($s[1]*$H)
  $bestLen=0; $bestX=0; $bestY=0; $bestStart=0; $bestEnd=0
  for($y=$y0-45; $y -le $y0+45; $y++){
    $run=0; $start=-1
    for($x=$x0-170; $x -le $x0+170; $x++){
      if($x -lt 0 -or $x -ge $W){ continue }
      if(IsTan $b.GetPixel($x,$y)){ if($run -eq 0){$start=$x}; $run++ }
      else {
        if($run -gt $bestLen){ $bestLen=$run; $bestX=[int](($start+$x-1)/2); $bestY=$y; $bestStart=$start; $bestEnd=$x-1 }
        $run=0
      }
    }
    if($run -gt $bestLen){ $bestLen=$run; $bestX=[int](($start+$x0+170-1)/2); $bestY=$y; $bestStart=$start; $bestEnd=$x0+170 }
  }
  # vertical extent through bestX
  $vBest=0; $vStart=0; $vEnd=0
  for($x=$bestX-3; $x -le $bestX+3; $x++){
    $run=0; $start=-1
    for($y=$y0-95; $y -le $y0+95; $y++){
      if($y -lt 0 -or $y -ge $H){continue}
      if(IsTan $b.GetPixel($x,$y)){ if($run -eq 0){$start=$y}; $run++ }
      else { if($run -gt $vBest){$vBest=$run; $vStart=$start; $vEnd=$y-1}; $run=0 }
    }
    if($run -gt $vBest){$vBest=$run; $vStart=$start; $vEnd=$y0+95}
  }
  $cy=[int](($vStart+$vEnd)/2)
  Write-Output ("{0}: width={1}px cx={2} ({3:0.000})  height={4}px cy={5} ({6:0.000})  xRange={7}-{8}" -f $n,$bestLen,$bestX,($bestX/$W),$vBest,$cy,($cy/$H),$bestStart,$bestEnd)
  $n++
}
$b.Dispose()
