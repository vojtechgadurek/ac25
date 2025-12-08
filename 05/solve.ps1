param (
    [string]$InputFile = "input.txt"
)


$ErrorActionPreference="stop"

class Range{
    [bigint]$Start
    [bigint]$End

    Range([bigint]$start, [bigint]$end) {
        $this.Start = $start
        $this.End = $end
    }
    Range([string]$rangeString) {
        $rangeParts = $rangeString -split '-'
        $this.Start = [bigint]$rangeParts[0]
        $this.End = [bigint]$rangeParts[1]
    }
}

function Parse-Input {
    param (
        [string]$InputString
    )
    $ranges = @()
    $query = @()
    $lines = $InputString -split '\n'
    $switch=$true
    foreach ($line in $lines) {
        if ($line.Trim() -eq "") {
            $switch=$false
            continue
        }
        if (-not $switch) {
            $query += [bigint]$line.Trim()
            continue
        }
        $range = [Range]::new($line)
        $ranges += $range
    }
    return $ranges, $query
}

function Range-Contains {
    param (
        [Range]$Range,
        [bigint]$Value
    )
    return ($Value -ge $Range.Start -and $Value -le $Range.End)
}

$ranges, $query = Parse-Input -InputString (Get-Content -Path $InputFile -Raw)
Write-Host "Ranges: $($ranges.Count), Query: $( $query.Count )"
$freshCount = 0
$count=0

$ordered = $ranges | Sort-Object -Property Start, End
    
$freshCount = 0
$last=0
foreach ($range in $ordered) {
    $end = $range.End
    $start=$last
    if ($range.Start -gt $last) {
        $start = $range.Start
    }
    if( $end -lt $start) {
        continue
    }
    Write-Host "Adding Range: $start - $end"
    $freshCount += ($end - $start + 1)
    $last = $end+1
}

Write-Host "Fresh Count: $freshCount"