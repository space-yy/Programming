# Övning 6 - Villkorssatser
$path = Read-Host 'Ange sökvägen till en fil'
# PathType Leaf kontrollerar att sökvägen är en fil och inte en katalog.
if ($path -and (Test-Path -LiteralPath $path -PathType Leaf)) {
    $file = Get-Item -LiteralPath $path
    # Length anger storleken i byte. 1MB motsvarar 1048576 byte.
    if ($file.Length -gt 1MB) { Write-Host 'Filen är större än 1 MB.' }
    else { Write-Host 'Filen är högst 1 MB.' }
} else { Write-Host 'Filen finns inte.' }

[int]$number = 0
if ([int]::TryParse((Read-Host 'Ange ett heltal'), [ref]$number)) {
    if ($number -gt 0) { Write-Host 'Positivt' }
    elseif ($number -lt 0) { Write-Host 'Negativt' }
    else { Write-Host 'Noll' }
} else { Write-Host 'Ogiltigt heltal.' }

[int]$age = 0
if ([int]::TryParse((Read-Host 'Ange ålder'), [ref]$age) -and $age -ge 0) {
    if ($age -ge 18) { Write-Host '18 år eller äldre.' }
    else { Write-Host 'Under 18 år.' }
} else { Write-Host 'Ogiltig ålder.' }
