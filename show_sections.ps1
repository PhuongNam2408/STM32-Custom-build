param(
  [string]$Elf = "firmware.elf"
)

# call readelf and parse; works with arm-none-eabi-readelf in PATH
$reader = "arm-none-eabi-readelf"
if (-not (Get-Command $reader -ErrorAction SilentlyContinue)) {
  $reader = "readelf"
  if (-not (Get-Command $reader -ErrorAction SilentlyContinue)) {
    Write-Error "Neither 'arm-none-eabi-readelf' nor 'readelf' found in PATH."
    exit 2
  }
}

# run readelf -W -S to get full width columns
$lines = & $reader -W -S $Elf 2>&1
if ($LASTEXITCODE -ne 0) {
  Write-Error $lines
  exit 3
}

$results = @()

foreach ($l in $lines) {
  # match typical readelf -S line:
  # [  1] .isr_vector     PROGBITS         08000000 00001000 00000188 00  WA  0   0  4
  if ($l -match '^\s*\[\s*(\d+)\]\s+(\S+)\s+\S+\s+([0-9A-Fa-f]+)\s+([0-9A-Fa-f]+)\s+([0-9A-Fa-f]+)') {
    $idx = [int]$Matches[1]
    if ($idx -eq 0) { continue }        # optional: skip index 0 if you want
    $name = $Matches[2]
    # push PSCustomObject
    $results += [PSCustomObject]@{
      Name = $name
      Addr = ('0x' + $Matches[3])
      Off  = ('0x' + $Matches[4])
      SizeHex = ('0x' + $Matches[5])
      SizeDec = [Convert]::ToInt32($Matches[5],16)
    }
  }
}

if ($results.Count -eq 0) {
  Write-Warning "No section lines parsed. Showing raw readelf output for inspection:"
  $lines | ForEach-Object { Write-Output $_ }
  exit 4
}

# show table sorted by address
$results | Sort-Object Addr |
  Format-Table -AutoSize
