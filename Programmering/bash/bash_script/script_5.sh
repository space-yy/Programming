#!/bin/sh

# Övning 17

# Kontrollerar att användaren har angett exakt en katalog som argument.
if [ $# -ne 1 ]
then
# Avslutar med felkod 1 om argumentantalet är fel.
exit 1
fi

# Går igenom synliga objekt i katalogen som anges i $1.
for f in "$1"/*
do
# Kontrollerar om objektet är en underkatalog.
if [ -d "$f" ]
then
# Visar katalogens namn utan hela sökvägen.
basename "$f"
# Anropar samma script rekursivt för att gå igenom underkatalogen.
"$0" "$f"
fi
done


# Övning 18

# Vid första anropet finns bara rotkatalogen som argument.
if [ $# -eq 1 ]
then
# Visar rotkatalogens sökväg.
echo "$1"
fi

# Går igenom synliga objekt i katalogen som anges i $1.
for f in "$1"/*
do
# Kontrollerar om objektet är en underkatalog.
if [ -d "$f" ]
then
# Visar underkatalogens namn med indrag och grenmarkering. $2 innehåller tidigare indrag.
echo "$2+- `basename $f`"
# Anropar samma script rekursivt för att gå igenom underkatalogen.
"$0" "$f" "$2|  "
fi
done
