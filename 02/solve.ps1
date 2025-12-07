param (
    [string]$InputPath = "input.txt",
    [bool]$DebugMode = $false
)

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
    $lines = $InputString -split ','
    foreach ($line in $lines) {
        $range = [Range]::new($line)
        $ranges += $range
    }
    return $ranges
}

function Int-GetDigitCount {
    param (
        [bigint]$Number
    )
    if ($Number -eq 0) {
        return 1
    }
    $str = $Number.ToString()
    return $str.Length - ($str[0] -eq '-' ? 1 : 0)
}

function FloorToEvenPowerOfTen {
    param (
        [bigint]$Number
    )
    $digitCount = Int-GetDigitCount -Number $Number

    if ($digitCount % 2 -eq 0) {
        return $Number
    }
    $result = [bigint]1
    for ($i = 1; $i -le ($digitCount ); $i++) {
        $result *= [bigint]10
    }
    return $result
}

function GetFirstHalfOfNumber {
    param (
        [bigint]$Number
    )
    $strnum = $Number.ToString()
    $halfLength = [Math]::Ceiling($strnum.Length / 2)
    return [bigint]$strnum.Substring(0, $halfLength)
}



function Repeat-Number{
    param (
        [bigint]$Number,
        [int]$Times
    )
    $result = ""
    for ($i = 1; $i -le $Times; $i++) {
        $result += $Number
    }
    return [bigint]$result
}

function CeilUp-Number{
    param (
        [bigint]$Number,
        [int]$Times
    )
    $digitCount = Int-GetDigitCount -Number $Number
    Write-Host "CeilUp-Number: Number=$Number, DigitCount=$digitCount, Times=$Times $($digitCount + ($Times - ($digitCount % $Times)))"
    if ($digitCount % $Times -eq 0) {
        return $Number
    }
    return [Math]::Pow(10, $digitCount + ($Times - ($digitCount % $Times)) -1  )
}

function Get-FirstNthDigits {
    param (
        [bigint]$Number,
        [int]$Nth
    )
    $strnum = $Number.ToString()
    $length =  $strnum.Length / $Nth
    Write-Host "Get-FirstNthDigits: Number=$Number, $strnum Nth=$Nth, Length=$length $($strnum.Length)"
    return [bigint]$strnum.Substring(0, $length)
}



function Get-InvalidIds {
    param (
        [Range]$Range,
        [int]$Times
    )
    $invalidIds = @()
    $startFirstHalf = CeilUp-Number -Number $Range.Start -Times $Times
    $base = Get-FirstNthDigits -Number $startFirstHalf -Nth $Times
    while ($true) {
        $testedId = Repeat-Number -Number $base -Times $Times
        Write-Host "Testing base: $base for Times: $Times => ID: $testedId (Range: $($Range.Start)-$($Range.End)) " 

        if ($testedId -gt $Range.End) {
            break
        }
        if ($testedId -ge $Range.Start -and $testedId -le $Range.End) {
            $invalidIds += $testedId
        }
        $base += 1
    }
    
    return $invalidIds
}


function Find-All-Invalid-Ids{
    param (
        [Range]$Range
    )
    $invalidIds = @()
    $times =2
    $maxTimes = $(Int-GetDigitCount -Number $Range.End ) + 1
    for ($i = $Times; $i -lt $maxTimes; $i++) {
        $ids = Get-InvalidIds -Range $Range -Times $i
        $invalidIds += $ids
    }
    return $invalidIds | Select-Object -Unique
}


function Main {
    param (
        [string]$InputPath,
        [bool]$DebugMode
    )
    $InputString = Get-Content -Path $InputPath -Raw
    $Ranges = Parse-Input -InputString $InputString
    $AllInvalidIds = @()
    foreach ($Range in $Ranges) {
        if ($Range.Start -gt $Range.End) {
            continue
        }
        $InvalidIds = Find-All-Invalid-Ids -Range $Range
        $InvalidIds = $InvalidIds | Where-Object { $_ -ge $Range.Start -and $_ -le $Range.End }
        $AllInvalidIds += $InvalidIds
    Write-Host "Range: $($Range.Start)-$($Range.End) => Invalid IDs: $($InvalidIds -join ', ')"
    
    }

    $sum = 0
    foreach ($id in $AllInvalidIds) {
        $sum += $id
    }
    Write-Host "Sum of invalid IDs: $sum"
    return $sum
}


Main -InputPath $InputPath -DebugMode $DebugMode