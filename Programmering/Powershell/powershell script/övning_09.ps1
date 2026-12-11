# Övning 9 - Filtrering och regex
# Skapar unika filer för övningens indata och resultat.
$id = [guid]::NewGuid().ToString('N')
$file = Join-Path $HOME "users-$id.txt"
$result = Join-Path $HOME "result-$id.txt"
Set-Content -LiteralPath $file -Value @('user1','user12','user123','user5','user55','Pasha') -Encoding UTF8
$users = Get-Content -LiteralPath $file
# ^ anger början och $ slutet av raden. {2} betyder exakt två.
$users | Where-Object { $_ -match '^user[0-9]$' }
$users | Where-Object { $_ -match '^user[0-9]{2}$' }
# SimpleMatch tolkar söktexten bokstavligt, inte som regex.
Select-String -LiteralPath $file -Pattern 'Pasha' -SimpleMatch
# Utesluter rader med siffran 5, sorterar och sparar resultatet.
$users | Where-Object { $_ -notmatch '5' } | Sort-Object | Set-Content -LiteralPath $result -Encoding UTF8
Write-Host "Resultat: $result"
