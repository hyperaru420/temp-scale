[CmdletBinding()]
param(
    [Parameter(Mandatory=$false, Position=0)]
    [Double]$Temperature,

    [Parameter(Mandatory=$false, Position=1)]
    [ValidateSet('C', 'F', 'K', 'c', 'f', 'k')]
    [String]$FromUnit
)

# Check if parameters were bound
$hasTemp = $PSBoundParameters.ContainsKey('Temperature')
$hasUnit = $PSBoundParameters.ContainsKey('FromUnit')

# If run interactively without both parameters, prompt the user
if (-not $hasTemp -or -not $hasUnit) {
    Write-Host "=============================================" -ForegroundColor Cyan
    Write-Host "         THERMOSHIFT TEMPERATURE CONVERTER   " -ForegroundColor Magenta
    Write-Host "=============================================" -ForegroundColor Cyan
    
    # Prompt for Temperature Value if not provided
    if (-not $hasTemp) {
        $tempInput = $null
        $parsedVal = 0.0
        while ($null -eq $tempInput -or -not [Double]::TryParse($tempInput, [ref]$parsedVal)) {
            $tempInput = Read-Host "Enter temperature value (e.g. 25)"
            if ($null -eq $tempInput -or $tempInput.Trim() -eq "") {
                Write-Host "Input cannot be empty. Please enter a valid number." -ForegroundColor Red
                $tempInput = $null
            } elseif (-not [Double]::TryParse($tempInput, [ref]$parsedVal)) {
                Write-Host "Invalid number format. Please enter a valid decimal number." -ForegroundColor Red
                $tempInput = $null
            }
        }
        $Temperature = $parsedVal
    }

    # Prompt for Unit if not provided
    if (-not $hasUnit) {
        $FromUnit = $null
        while ($FromUnit -notin @('C', 'F', 'K')) {
            $unitInput = Read-Host "Enter unit of measurement (C, F, or K)"
            if ($null -ne $unitInput) {
                $FromUnit = $unitInput.Trim().ToUpper()
            }
            if ($FromUnit -notin @('C', 'F', 'K')) {
                Write-Host "Invalid unit. Please enter C, F, or K." -ForegroundColor Red
            }
        }
    }
} else {
    $FromUnit = $FromUnit.ToUpper()
}

# Absolute Zero Check
$absZeroLimit = @{
    'C' = -273.15
    'F' = -459.67
    'K' = 0.0
}

if ($Temperature -lt $absZeroLimit[$FromUnit]) {
    Write-Host "[ERROR] Temperature ($Temperature $FromUnit) is below absolute zero ($($absZeroLimit[$FromUnit]) $FromUnit)!" -ForegroundColor Red
    Exit 1
}

# Calculations
function Convert-FromCelsius {
    param([Double]$c)
    $f = $c * 9/5 + 32
    $k = $c + 273.15
    return [PSCustomObject]@{ Celsius = $c; Fahrenheit = $f; Kelvin = $k }
}

function Convert-FromFahrenheit {
    param([Double]$f)
    $c = ($f - 32) * 5/9
    $k = $c + 273.15
    return [PSCustomObject]@{ Celsius = $c; Fahrenheit = $f; Kelvin = $k }
}

function Convert-FromKelvin {
    param([Double]$k)
    $c = $k - 273.15
    $f = $c * 9/5 + 32
    return [PSCustomObject]@{ Celsius = $c; Fahrenheit = $f; Kelvin = $k }
}

# Perform Conversion
$results = $null
switch ($FromUnit) {
    'C' { $results = Convert-FromCelsius $Temperature }
    'F' { $results = Convert-FromFahrenheit $Temperature }
    'K' { $results = Convert-FromKelvin $Temperature }
}

# Output format
Write-Host "`n--- Conversion Results ---" -ForegroundColor White
$deg = [char]176
if ($FromUnit -eq 'C') {
    Write-Host "Input:       " -NoNewline; Write-Host "$($results.Celsius) $($deg)C" -ForegroundColor Green
    Write-Host "Fahrenheit:  " -NoNewline; Write-Host "$([Math]::Round($results.Fahrenheit, 2)) $($deg)F" -ForegroundColor Yellow
    Write-Host "Kelvin:      " -NoNewline; Write-Host "$([Math]::Round($results.Kelvin, 2)) K" -ForegroundColor Cyan
} elseif ($FromUnit -eq 'F') {
    Write-Host "Celsius:     " -NoNewline; Write-Host "$([Math]::Round($results.Celsius, 2)) $($deg)C" -ForegroundColor Green
    Write-Host "Input:       " -NoNewline; Write-Host "$($results.Fahrenheit) $($deg)F" -ForegroundColor Yellow
    Write-Host "Kelvin:      " -NoNewline; Write-Host "$([Math]::Round($results.Kelvin, 2)) K" -ForegroundColor Cyan
} elseif ($FromUnit -eq 'K') {
    Write-Host "Celsius:     " -NoNewline; Write-Host "$([Math]::Round($results.Celsius, 2)) $($deg)C" -ForegroundColor Green
    Write-Host "Fahrenheit:  " -NoNewline; Write-Host "$([Math]::Round($results.Fahrenheit, 2)) $($deg)F" -ForegroundColor Yellow
    Write-Host "Input:       " -NoNewline; Write-Host "$($results.Kelvin) K" -ForegroundColor Cyan
}
Write-Host "--------------------------" -ForegroundColor White
