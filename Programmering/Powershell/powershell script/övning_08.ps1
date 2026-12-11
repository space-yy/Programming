# Övning 8 - Arrayer och sortering
# @() skapar en array med flera värden.
$users = @('user5','user2','user3','user1','user4')
# += lägger till ett nytt värde i arrayen.
$users += 'user6'
$users = @($users | Sort-Object)
$users
Write-Host "Antal användare: $($users.Count)"
# Contains kontrollerar om hela värdet finns i arrayen.
$name = Read-Host 'Ange användarnamn'
if ($users -contains $name) { Write-Host 'Användaren finns.' }
else { Write-Host 'Användaren finns inte.' }
