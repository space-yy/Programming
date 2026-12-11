#!/bin/sh

# Övning 1
# Listar alla textfiler i den angivna kurskatalogen.
ls sökväg/till/katalog/*.txt

# Visar hur dubbla citattecken skrivs ut med escape-tecken.
echo Pasha säger \"Hejsan\"
# Visar hur apostrof och dollartecken skrivs ut bokstavligt.
echo Jag vann \$100 på Lotto
# Visar hur specialtecken kan skrivas ut utan att skalet tolkar dem.
echo Kommentar: \\\* Vissa \*\\


# Övning 2
# Byter arbetskatalog.
cd
# Visar sökvägen till aktuell katalog.
pwd

# Skapar huvudkatalog och underkatalog, även om huvudkatalogen saknas.
# Flaggan -p skapar även eventuella överordnade kataloger som saknas.
mkdir -p Mapp/innermapp

# Kopierar en textfil från användarens hemkatalog till angiven underkatalog.
cp ~/Documents/lista.txt Mapp/innermapp/

# Byter till den skapade underkatalogen.
cd Mapp/innermapp
# Listar innehållet i aktuell katalog.
ls

# Flyttar listan till överordnad katalog (..).
mv liste.txt ..

# Byter till användarens hemkatalog.
cd
# Tar bort den angivna katalogen om den är tom.
rmdir Mapp/innermapp
# Tar bort den angivna filen.
rm Mapp/lista.txt
# Tar bort den angivna katalogen om den är tom.
rmdir Mapp


# Övning 3

# Visar textfilen sida för sida.
more lista.txt

# Visar detaljer, inklusive filens rättigheter.
ls -l

# Tar bort ägarens skrivrättighet.
chmod u-w lista.txt

# Visar detaljer, inklusive filens rättigheter.
ls -l

# Återställer ägarens skrivrättighet.
chmod u+w lista.txt


# Övning 4
# Visar de sista fem raderna.
tail -n -5 lista.txt
# Visar innehållet från rad fem och framåt.
tail -n +5 lista.txt
# Visar de första fem raderna.
head -5 lista.txt
# Visar de första tio raderna (standard).
head lista.txt


# Övning 5
# Hoppar över fem rubrikrader, filtrerar användarnamn efter antal siffror och sorterar från tredje kolumnen. > skriver över filen, >> lägger till.
tail -n +6 lista.txt | grep 'user[0-9]$' | sort -k 3 > temp
# Hoppar över fem rubrikrader, filtrerar användarnamn efter antal siffror och sorterar från tredje kolumnen. > skriver över filen, >> lägger till.
tail -n +6 lista.txt | grep 'user[0-9]\{2\}$' | sort -k 3 >> temp
# Hoppar över fem rubrikrader, filtrerar användarnamn efter antal siffror och sorterar från tredje kolumnen. > skriver över filen, >> lägger till.
tail -n +6 lista.txt | grep 'user[0-9]\{3\}$' | sort -k 3 >> temp
# Visar det sammanställda resultatet.
cat temp
# Tar bort den angivna filen.
rm temp

# Sorterar raderna från rad sex efter andra kolumnen.
tail -n +6 lista.txt | sort -k 2


# Övning 6
# Söker efter namnet LAURENT med mellanslag på båda sidor.
grep ' Pasha ' lista.txt

# Utesluter rader som slutar med user följt av exakt tre siffror.
tail -n +5 lista.txt | grep -v 'user[0-9]\{3\}$'

# Söker efter user följt av valfria tecken och därefter siffran 1.
grep 'user.*1' lista.txt


# Övning 7
# Skapar eller skriver över textfilen med första raden.
echo Lyckas jag > text1.txt
# Lägger till andra raden utan att skriva över filen.
echo omdirigera >> text1.txt
# Lägger till tredje raden.
echo standardutdata \? >> text1.txt

# Visar hela textfilen.
cat lista.txt
# Skriver filens innehåll till en ny fil.
cat lista.txt > lista2.txt
# Tar bort den angivna filen.
rm lista2.txt
# Skickar innehållet via en pipe till tail som visar sista fem raderna.
cat lista.txt | tail -5

# Tar ut de första tio raderna och visar sedan rad fem till tio.
head -n 10 lista.txt | tail -n +5
