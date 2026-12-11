# Övning 3 - Läsa och skriva filer
# Skapar en unik textfil i användarens hemkatalog.
$file = Join-Path $HOME ('text-' + [guid]::NewGuid().ToString('N') + '.txt')
# Set-Content skriver innehållet till filen.
Set-Content -LiteralPath $file -Value @('Rad 1','Rad 2','Rad 3','Rad 4','Rad 5') -Encoding UTF8
# Add-Content lägger till rader utan att skriva över befintlig text.
Add-Content -LiteralPath $file -Value @('Rad 6','Rad 7') -Encoding UTF8
Get-Content -LiteralPath $file
# TotalCount visar de första raderna och Tail de sista.
Get-Content -LiteralPath $file -TotalCount 3
Get-Content -LiteralPath $file -Tail 2
# Räknar antalet rader som läses från filen.
(Get-Content -LiteralPath $file | Measure-Object).Count
Write-Host "Filen sparades i $file"
