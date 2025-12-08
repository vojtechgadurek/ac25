param (
 [string]$InputFile
)

$ErrorActionPreference = 'Stop'


function MaxJoltage{
    param (
        [int[]] $digits,
        [int] $offst,
        [int] $length,
        [hashtable] $cache
    )
    $key = "$offst|$length"
    if ($cache -and $cache.ContainsKey($key)) {
        return $cache[$key]
    }
    if ($length -eq 0) {
        return 0
    }




    $sum=[Math]::Pow(10, $length-1) *$digits[$offst]
    $val1=(MaxJoltage -digits $digits -offst ($offst + 1) -length ($length - 1) -cache $cache)+$sum
    if ($length + $offst -eq $digits.Length) {
        $val2=0
    }else {
        $val2 = MaxJoltage -digits $digits -offst ($offst + 1) -length $length -cache $cache 

    }

    

    $max= [Math]::Max($val1, $val2)
    $cache[$key] = $max
    #Write-Host "MaxJoltage: Offst=$offst, Length=$length => MaxJoltage=$max"
    return $max
}


function Parse-Input {
    param (
        [string]$InputString
    )
    
    return $InputString -split '\n'
}

function Parse-Bank {
    param (
        [string]$BankString
    )
    $ans= @()
    foreach ($c in $BankString.Trim().ToCharArray()) {
        $ans += [int]"$c"
        }
    
    return $ans
}    

$inputString = Get-Content -Path $InputFile -Raw
$banks= Parse-Input -InputString $InputString
$voltages = 0
$i=0
foreach ($bank in $banks) {
        
        $cache = @{}

        $digits = Parse-Bank -BankString $bank
        if ($digits.Length -eq 0) {
            continue
        }
        Write-Host "Bank Digits: $($digits -join ',')"
        $voltage = MaxJoltage -digits $digits -offst 0 -length 12 -cache $cache
        $voltages += $voltage
    Write-Host "Bank: $i=> Max Joltage: $voltage $bank"
    $i++
}
Write-Host "Total Max Joltage: $voltages"
