# Övning 5 - Användarinmatning
# Read-Host läser användarens svar som text.
$name = Read-Host 'Ange ditt namn'
$age = Read-Host 'Ange din ålder'
Write-Host "Hej $name, du är $age år."
# TryParse kontrollerar att inmatningen kan omvandlas till heltal.
[int]$first = 0
[int]$second = 0
if ([int]::TryParse((Read-Host 'Ange första heltalet'), [ref]$first) -and
    [int]::TryParse((Read-Host 'Ange andra heltalet'), [ref]$second)) {
    Write-Host "Summan är $($first + $second)"
} else {
    Write-Host 'Ogiltigt heltal.'
}
# Test-Path kontrollerar om sökvägen finns.
$path = Read-Host 'Ange en sökväg'
if ($path -and (Test-Path -LiteralPath $path)) {
    Write-Host 'Sökvägen finns.'
} else {
    Write-Host 'Sökvägen finns inte.'
}
