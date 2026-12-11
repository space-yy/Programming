# Övning 10 - Funktioner och meny
# Varje funktion ansvarar för ett menyalternativ.
function Show-Date { Get-Date }
function Show-Computer { Write-Output $env:COMPUTERNAME }
function Show-User { Write-Output $env:USERNAME }
function Show-Files { Get-ChildItem -Path $HOME }

# While upprepar menyn tills användaren väljer 0.
$choice = ''
while ($choice -ne '0') {
    Write-Host '=========================='
    Write-Host '         HUVUDMENY'
    Write-Host '1. Visa datum och tid'
    Write-Host '2. Visa datornamn'
    Write-Host '3. Visa aktuell användare'
    Write-Host '4. Lista filer'
    Write-Host '0. Avsluta'
    $choice = Read-Host 'Ange ditt val'
    # Switch jämför valet med alternativen och anropar rätt funktion.
    switch ($choice) {
        '1' { Show-Date }
        '2' { Show-Computer }
        '3' { Show-User }
        '4' { Show-Files }
        '0' { Write-Host 'Avslutar.' }
        default { Write-Host 'Ogiltigt val.' }
    }
}
