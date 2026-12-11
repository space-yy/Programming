# Övning 4 - Variabler och datatyper
$name = 'Pasha'
[int]$age = 25
$computerName = $env:COMPUTERNAME
[int]$first = 20
[int]$second = 5
# Utför beräkningar och sparar resultaten i variabler.
$sum = $first + $second
$difference = $first - $second
$product = $first * $second
$quotient = $first / $second
Write-Output "$name är $age år och använder $computerName."
Write-Output "Summa: $sum, differens: $difference, produkt: $product, kvot: $quotient"
# GetType visar vilken datatyp variabelns värde har.
$name.GetType().Name
$age.GetType().Name
$quotient.GetType().Name
