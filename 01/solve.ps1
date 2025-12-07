param(
    [Parameter(Mandatory=$true)]
    [string]$InputPath,
    [switch]$DebugMode
)

enum Direction {
    Right
    Left
}

class InstructionToken {
    [int]$Value
    [Direction]$Direction
    InstructionToken([int]$value, [Direction]$direction) {
        $this.Value = $value
        $this.Direction = $direction
    }
    InstructionToken([string]$tokenString){
        $firstChar = $tokenString[0]
        switch ($firstChar) {
            'R' { $this.Direction = [Direction]::Right }
            'L' { $this.Direction = [Direction]::Left }
            default { throw "Invalid direction character: $firstChar" }
        }
        $this.Value = [int]$tokenString.Substring(1)
    }
}

function TokenizeInput {
    param (
        [string]$InputString
    )
    $tokens = @()
    $lines = $InputString -split '\n'
    foreach ($line in $lines) {

        $line = $line.Trim()
        if ($line -ne '') {
            $token = [InstructionToken]::new($line)
            $tokens += $token
        }
    }
    return $tokens
}

function Apply-Instruction {
    param (
        [int]$CurrentPosition,
        [InstructionToken]$Instruction
    )
    switch ($Instruction.Direction) {
        ([Direction]::Right) { return $CurrentPosition + $Instruction.Value }
        ([Direction]::Left) { return $CurrentPosition - $Instruction.Value }
        default { throw "Invalid direction: $($Instruction.Direction)" }
    }
}


$InputString = Get-Content -Path $InputPath -Raw
$Tokens = TokenizeInput -InputString $InputString
$Position = 50
$zeroPositionsFound = 0
$Base = 100000000
$Position = $Position + $Base
foreach ($Token in $Tokens) {
    $LastPosition = $Position
    $NRotations = [Math]::Floor([Math]::Abs(($Token.Value) / 100))
    $Token.Value = $Token.Value % 100

    $zeroPositionsFound += $NRotations

    

    $Position = Apply-Instruction -CurrentPosition $Position -Instruction $Token

    if ($LastPosition % 100 -eq 0){
        continue
    }

    #Write-Host "$($Token.Value) = $($LastPosition % 100) = $(100 - ($LastPosition % 100))"

    if( $Token.Direction -eq [Direction]::Left -and $Token.Value -ge $LastPosition % 100) {
        $zeroPositionsFound += 1
    }

    if ( $Token.Direction -eq [Direction]::Right -and ($Token.Value) -ge 100 - ($LastPosition % 100)) {
        $zeroPositionsFound += 1
    }
    if ($DebugMode) {
        Write-Host "Position before: $LastPosition, after: $Position, positions at zero: $zeroPositionsFound token: $($Token.Direction) $($Token.Value)"
    }

    if ($Position -lt 0) {
        throw "Position went negative!"
    }

    
}
Write-Host $zeroPositionsFound

