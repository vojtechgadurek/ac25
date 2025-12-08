param(
    [string]$InputPath
)
$ErrorActionPreference='stop'

enum OperationType {
    add
    multiply
}

function Parse-NumberLine {
    param (
        [string]$lineString
    )
    return $lineString.Split(" ")  | Where-Object { $_ -ne '' } |ForEach-Object { [bigint]$_ }
}



function Parse-Numbers{
    param (
        [string[]]$numbersStrings
    )

    $groups=@()
    $count=0
    $lenght=$lines.Count
    $group=@()
    $maxWitdh=$lines[0].Length
    while ($true){
        $i=$count
        $endgroup=$true
        foreach( $line in $lines){
            if ($line[$i] -ne ' '){
                $endgroup=$false
                break
            }
        }
        if ($endgroup){
            $groups+=,$group
            $group=@()
            $count++
            continue
        }
        
        $num=""
        foreach( $line in $lines[0..($lines.Count -2)]){
            $num+=$line[$i]
        }
        Write-Host "Parsed number: $num"
        $group+= [bigint]$num
        $count++
        if ($count -ge $maxWitdh){
            $groups+=,$group

        break
    }
}
    return $groups
}
function Apply-Operation {
    param (
        [bigint]$CurrentValue,
        [OperationType]$Operation,
        [bigint]$Operand
    )
    switch ($Operation) {
        ([OperationType]::add) { return $CurrentValue + $Operand }
        ([OperationType]::multiply) { return $CurrentValue * $Operand }
        default { throw "Invalid operation: $($Operation)" }
    }
}

function Parse-OperationLine {
    param (
        [string]$lineString
    )
    $parts = $lineString.Trim().Split()
    Write-Host "Operation Parts: $parts"
    $ops = @()
    foreach ($part in $parts) {
        $part = $part.Trim()
        if ($part -eq '') {
            continue
        }
        $ops += Parse-Operation -operationString $part
    }
    return $ops
}

function Parse-Operation {
    param (
        [string]$operationString
    )

    $opType = switch ($operationString) {
        '+' { [OperationType]::add }
        '*' { [OperationType]::multiply }
        default { throw "Invalid operation type: $($operationString)" }
    }
    Write-Host "Parsed Operation: $operationString => $opType"
    return $opType
}


function Parse-Input {
    param (
        [string]$InputString
    )
    
    $lines = $InputString -split '\n' 
    $lastline = $lines[-1].Trim()
    $operations = Parse-OperationLine -lineString $lastline

    Write-Host "Parsed Operations: $operations"
    $x =($lines[0..($lines.Count - 2)])
    Write-Host "Number Lines: $x"
    $numbergroups = Parse-Numbers -numbersStrings $x
    return $numbergroups, $operations
    }

$numbergroups, $operations = Parse-Input -InputString (Get-Content -Path $InputPath -Raw)
Write-Host $operations

$res=0
for($i=0; $i -lt $operations.Count; $i++) {
    $operation = $operations[$i]
    $numbergroup = $numbergroups[$i]
    $currentValue = $numbergroup[0]
    foreach( $num in $numbergroup[1..($numbergroup.Count -1)]){
        $currentValue = Apply-Operation -CurrentValue $currentValue -Operation $operation -Operand $num
    }
    Write-Host "After operation $operation on group $numbergroup => Result: $currentValue"
    $res += $currentValue
}
Write-Host "Final Result: $res"