# Slices each sheets/m{i}.png (5 evolution stages in one row) into
# 5 equal-width sprites: m{i}_s0.png … m{i}_s4.png next to this script.
Add-Type -AssemblyName System.Drawing
$dir = Split-Path -Parent $MyInvocation.MyCommand.Path
$sheets = Get-ChildItem (Join-Path $dir 'sheets\m*.png') -ErrorAction SilentlyContinue
if (-not $sheets) { Write-Host 'No sheets found in sheets\ — run generate.sh first.'; exit 1 }

foreach ($sheet in $sheets) {
  if ($sheet.BaseName -notmatch '^m(\d+)$') { continue }
  $i = $Matches[1]
  $img = [System.Drawing.Bitmap]::FromFile($sheet.FullName)
  $cellWidth = [int][Math]::Floor($img.Width / 5)
  for ($s = 0; $s -lt 5; $s++) {
    $rect = New-Object System.Drawing.Rectangle ($s * $cellWidth), 0, $cellWidth, $img.Height
    $cell = $img.Clone($rect, $img.PixelFormat)
    $cell.Save((Join-Path $dir "m${i}_s${s}.png"), [System.Drawing.Imaging.ImageFormat]::Png)
    $cell.Dispose()
  }
  $img.Dispose()
  Write-Host "sliced m$i -> 5 sprites"
}
Write-Host 'Slicing complete.'
