#!/bin/sh
# Övning 11

# Hämtar datum och tid i RFC 2822-format -Mon, 07 Sep 2024 20:00:00 +0100.
date=`date -R`
# Plockar ut veckodagen (första fältet).
weekday=`echo $date | cut -f1 -d' '`
# Plockar ut dagens nummer (andra fältet).
day=`echo $date | cut -f2 -d' '`
# Plockar ut månaden (tredje fältet).
month=`echo $date | cut -f3 -d' '`
# Plockar ut året (fjärde fältet).
year=`echo $date | cut -f4 -d' '`
# Plockar ut klockslaget (femte fältet).
time=`echo $date | cut -f5 -d' '`

# Översätter engelska veckodagsförkortningar till svenska.
case $weekday in
Sun,) weekday=Söndag ;;
Mon,) weekday=Måndag ;;
Tue,) weekday=Tisdag ;;
Wed,) weekday=Onsdag ;;
Thu,) weekday=Torsdag ;;
Fri,) weekday=Fredag ;;
Sat,) weekday=Lördag ;;
esac

# Översätter engelska månadsförkortningar till svenska.
case $month in
Jan) month=januari ;;
Feb) month=februari ;;
Mar) month=mars ;;
Apr) month=april ;;
May) month=maj ;;
Jun) month=juni ;;
Jul) month=juli ;;
Aug) month=augusti ;;
Sep) month=september ;;
Oct) month=oktober ;;
Nov) month=november ;;
Dec) month=december ;;
esac


# Övning 12
# Läser källfilen en rad i taget.
while read rad
do
    # Bygger upp den översatta raden; börjar med en tom sträng.
    trad=""
    # Delar raden i ord och behandlar varje ord separat.
    for ord in $rad
    do
        # Söker ordet i ordlistans första fält och hämtar ordsvarande översättning i andra fältet.
        t=`grep "^$ord " ordbok.txt | cut -f2 -d' '`
        # Bygger upp den översatta raden; börjar med en tom sträng.
        trad="$trad $t"
    done
   # Sparar den översatta raden i textfilen utan att skriva över befintligt innehåll.
echo "$translation" >> swedish.txt

# Läser innehållet från den engelska textfilen rad för rad.
done < english.txt


# Övning 13
# Startvärde för användarens menyval.
val=0

# Upprepar menyn tills användaren anger -2.
while [ $val -ne -2 ]
do
# Visar aktuell katalog.
pwd
# Startar numreringen av kataloger från ett.
i=1

# Går igenom synliga objekt i aktuell katalog.
for d in *
do
    # Kontrollerar om objektet är en katalog.
    if [ -d "$d" ]
    then
        # Visar katalogens nummer och namn.
        echo "$i $d"
        # Ökar räknaren med ett.
        i=`expr $i + 1`
    fi
done

# Läser användarens val (-1 = upp, -2 = avsluta, positivt tal = katalognummer).
read val

# Kontrollerar om användaren vill gå upp en nivå.
if [ "$val" -eq -1 ]
then
    # Byter till överordnad katalog.
    cd ..
fi

# Ett positivt val innebär att en underkatalog ska väljas.
if [ "$val" -gt 0 ]
then
    # Startar numreringen av kataloger från ett.
    i=1
    # Går igenom synliga objekt i aktuell katalog.
    for d in *
    do
        # Kontrollerar om objektet är en katalog.
        if [ -d "$d" ]
        then
            # Jämför katalogens nummer med användarens val.
            if [ $i -eq "$val" ]
            then
                # Byter till den valda katalogen.
                cd "$d"
            fi
            # Ökar räknaren med ett.
            i=`expr $i + 1`
        fi
    done
fi
done
