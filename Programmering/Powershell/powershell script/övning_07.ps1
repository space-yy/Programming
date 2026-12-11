# Övning 7 - Loopar
# Ökar räknaren med ett efter varje varv.
for ($i = 1; $i -le 10; $i++) { Write-Output $i }
# Minskar räknaren med ett efter varje varv.
for ($i = 10; $i -ge 1; $i--) { Write-Output $i }
# File filtrerar bort kataloger. Foreach går igenom varje fil.
foreach ($file in (Get-ChildItem -Path $HOME -File)) {
    Write-Output "$($file.Name): $($file.Length) byte"
}
# Upprepar frågan tills användaren skriver exit.
$answer = ''
while ($answer -ne 'exit') {
    $answer = Read-Host 'Skriv exit för att avsluta'
}
