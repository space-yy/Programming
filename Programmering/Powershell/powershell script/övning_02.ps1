# Övning 2 - Filhantering
# Skapar en unik övningskatalog så att befintliga filer inte påverkas.
$root = Join-Path $HOME ('Mapp-' + [guid]::NewGuid().ToString('N'))
$subfolder = Join-Path $root 'innermapp'
New-Item -ItemType Directory -Path $root -ErrorAction Stop
New-Item -ItemType Directory -Path $subfolder -ErrorAction Stop

# Skapar en textfil och kopierar den till underkatalogen.
$file = Join-Path $root 'lista.txt'
New-Item -ItemType File -Path $file -ErrorAction Stop
$copy = Join-Path $subfolder 'lista.txt'
Copy-Item -LiteralPath $file -Destination $copy -ErrorAction Stop
# Flyttar kopian tillbaka till huvudkatalogen med ett nytt namn.
$moved = Join-Path $root 'kopia.txt'
Move-Item -LiteralPath $copy -Destination $moved -ErrorAction Stop
Rename-Item -LiteralPath $moved -NewName 'ny_lista.txt' -ErrorAction Stop

# Tar endast bort de filer och kataloger som övningen skapade.
Remove-Item -LiteralPath (Join-Path $root 'ny_lista.txt'), $file -ErrorAction Stop
Remove-Item -LiteralPath $subfolder -ErrorAction Stop
Remove-Item -LiteralPath $root -ErrorAction Stop
