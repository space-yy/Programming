# Övning 1 - Navigering
# Visar aktuell arbetskatalog.
Get-Location

# Byter till användarens hemkatalog.
Set-Location $HOME
# Listar filer och kataloger.
Get-ChildItem
# Force inkluderar även dolda objekt.
Get-ChildItem -Force
# Går upp en nivå i katalogstrukturen.
Set-Location ..
