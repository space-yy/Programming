#!/bin/sh

# Övning 8 – Script 1
# Skapar katalogen som anges som första argument ($1).
mkdir "$1"
# Kopierar filen i andra argumentet ($2) till den nya katalogen.
cp "$2" "$1"


# Övning 8 – Script 2
# Tar bort matchande filer i katalogen. Varning: filerna raderas utan papperskorg.
rm "$1"/*
# Tar bort katalogen om den är tom.
rmdir "$1"


# Övning 8 – Script 3
# Skapar katalogen Mapp.
mkdir Mapp
# Sparar namn på textfiler i en lista och skriver över eventuell tidigare lista.
ls *.txt > Mapp/lista.txt
# Lägger till namn på shellscript i listan.
ls *.sh >> Mapp/lista.txt
# Hämtar sista filnamnet ur listan och kopierar den filen till Mapp.
cp "$(tail -n 1 Mapp/lista.txt)" Mapp
# Tar bort den tillfälliga listan.
rm Mapp/lista.txt


# Övning 9
# Räknar vanliga filer som slutar på .txt.
echo "Det finns `ls -al | grep -c '^-.*\.txt$'` .txt-filer"
# Räknar vanliga filer som slutar på .sh.
echo "Det finns `ls -al | grep -c '^-.*\.sh$'` .sh-filer"
# Räknar dolda vanliga filer, vars namn börjar med punkt.
echo "Det finns `ls -al | grep -c '^-.* \.'` dolda filer"
# Utesluter txt-, sh- och dolda filer och räknar återstående vanliga filer.
echo "Det finns `ls -al | grep -v '\.txt$' | grep -v '\.sh$' | grep -v ' \.' | grep -c '^-'` övriga filer"


# Övning 10
# Byter till hemkatalogen.
cd
# Kopierar en textfil från användarens hemkatalog till aktuell katalog.
cp ~/Documents/lista.txt .

# Hoppar över rubrikrader, filtrerar användarnamn, sorterar från tredje kolumnen och hämtar första eller sista radens första fält.
tail -n +6 lista.txt | grep 'user[0-9]$' | sort -k3 | head -n1 | cut -f1 -d' '

# Hoppar över rubrikrader, filtrerar användarnamn, sorterar från tredje kolumnen och hämtar första eller sista radens första fält.
tail -n +6 lista.txt | grep 'user[0-9]\{3\}$' | sort -k3 | tail -n1 | cut -f1 -d' '


# Hämtar första fältet från rad sex och räknar namn som har minst $1 men inte minst $2 tecken. Förutsätter numeriska argument.
echo "Det finns `tail -n +6 lista.txt | cut -f1 -d' ' | grep '.\{'$1'\}' | grep -v '.\{'$2'\}' | wc -l | tr -d ' '` användare"
