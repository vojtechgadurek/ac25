param (
    [Parameter(Mandatory=$true)]
    [int]$Day,
    
    [Parameter(Mandatory=$true)]
    [string]$CookieFile
)


function Parse-Cookie {
    param (
        [string]$CookieString
    )
    $cokkieParts = $CookieString -split '='
    return [PSCustomObject]@{
        Name = $cokkieParts[0]
        Value = $cokkieParts[1]
    }
    
}

function Parse-Cookies {
    param (
        [string[]]$CookiesString
    )
    $cookieObjects = @()
    $CookiesString = $CookiesString -split '\n'
    foreach ($CookieString in $CookiesString) {
        $cookieObjects += Parse-Cookie -CookieString $CookieString.Trim()
    }
    return $cookieObjects
}


$CookieContent = Get-Content -Path $CookieFile -Raw
$CookieObjects = Parse-Cookies -CookiesString $CookieContent
$Headers = @{}
foreach ($Cookie in $CookieObjects) {
    $Headers["Cookie"] += "$($Cookie.Name)=$($Cookie.Value); "
}
$OutputPath = ".\$($Day.ToString('D2'))\input.txt"


Invoke-WebRequest -Uri "https://adventofcode.com/2025/day/$Day/input" -Headers $Headers -OutFile $OutputPath