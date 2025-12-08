param (
    [string]$InputPath = "input.txt"
)

$ErrorActionPreference = 'Stop'

enum TileType {
    empty
    roll
}


function Parse-Line {
    param (
        [string]$lineString
    )
    $tiles = @()
    $lineString = $lineString.Trim()
    $tiles += [TileType]::empty
    $tiles += [TileType]::empty
    foreach ($char in $lineString.ToCharArray()) {
        switch ($char) {
            '.' { $tiles += [TileType]::empty }
            '@' { $tiles += [TileType]::roll }
            default { throw "Invalid tile character: $char" }
        }
    }
    $tiles += [TileType]::empty
    $tiles += [TileType]::empty
    return $tiles
}

function Parse-Input {
    param (
        [string]$InputString
    )
    $lines = @($InputString -split '\n')

    $length = $lines[0].Trim().Length
    $emptyLine = ('.' * $length)
    $lines = @($emptyLine, $emptyLine) + $lines + @($emptyLine, $emptyLine)
    $grid = @()
    foreach ($line in $lines) {
        $tiles = Parse-Line -lineString $line
        $grid += ,$tiles
    }
    return $grid
}


function Count-EmptyRollsAround {
    param (
        [TileType[][]]$Grid,
        [int]$X,
        [int]$Y
    )
    $count = 0
    for ($dy = -1; $dy -le 1; $dy++) {
        for ($dx = -1; $dx -le 1; $dx++) {
            if ($dx -eq 0 -and $dy -eq 0) {
                continue
            }
            if ($Grid[$Y + $dy][$X + $dx] -eq [TileType]::roll) {
                $count++
            }
        }
    }
    return $count
}


function CountRollsWithLessThenFourRollsAround {
    param (
        [TileType[][]]$Grid,
        [int[][]]$modified
    )
    $count = 0

    $newmodified = @()
    foreach ($mod in $modified) {
        $x = $mod[0]
        $y = $mod[1]
        if ($Grid[$y][$x] -ne [TileType]::roll) {
            continue
        }
        if ((Count-EmptyRollsAround -Grid $Grid -X $x -Y $y) -lt 4) {
            $count++
            $Grid[$y][$x] = [TileType]::empty
            foreach ($dy in -1..1) {
                foreach ($dx in -1..1) {

                    if ($Grid[$y + $dy][$x + $dx] -eq [TileType]::roll) {
                        $newmodified += ,@(($x + $dx), ($y + $dy))
                    }
                }
            }
        }


    }

    return $count, $newmodified, $Grid
}

function Print-Grid {
    param (
        [TileType[][]]$Grid
    )
    foreach ($row in $Grid) {
        $line = ""
        foreach ($tile in $row) {
            switch ($tile) {
                { $_ -eq [TileType]::empty } { $line += '.'; continue }
                { $_ -eq [TileType]::roll }  { $line += '@'; continue }
                default                       { $line += '?'; continue }
            }
        }
        Write-Host $line
    }
}

function Main {
    param (
        [string]$InputPath
    )

    $InputString = Get-Content -Path $InputPath -Raw
    $Grid = Parse-Input -InputString $InputString
    $sum = 0
    $modified = @()
    $height = $Grid.Length
    $width = $Grid[0].Length
    foreach ($y in 1..($height - 2)) {
        foreach ($x in 1..($width - 2)) {
            if ($Grid[$y][$x] -eq [TileType]::roll) {
                $modified += ,@($x, $y)
            }
        }
    }

    while ($true) {
        $count, $modified, $Grid = CountRollsWithLessThenFourRollsAround -Grid $Grid -modified $modified
        if ($count -eq 0) {
            break
        }
        Write-Host "Count: $count"
        $sum += $count
    }


    Print-Grid -Grid $Grid
    return $sum
}

Main -InputPath $InputPath
