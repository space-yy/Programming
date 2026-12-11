#!/bin/sh
# Övning 14

# Upprepar så länge det finns argument kvar ($# är antalet argument).
while [ $# -ne 0 ]
do
# Kontrollerar att första argumentet är en vanlig fil och att den är läsbar.
if [ -f "$1" -a -r "$1" ]
then
# Visar filens innehåll.
cat "$1"
else
# Visar ett felmeddelande om filen inte kan läsas.
echo "$1 kan inte läsas"
fi
# Tar bort första argumentet så nästa argument blir $1.
shift
done


# Övning 15

# Kontrollerar att exakt ett eller två argument har angetts.
if [ $# -ne 1 -a $# -ne 2 ]
then
# Visar hur scriptet ska användas.
echo "Användning: reverse.sh fil1 [fil2]"
# Avslutar med felkod 1.
exit 1
fi

# Med två argument används en separat målfil.
if [ $# -eq 2 ]
then
# Kopierar källfilen till målfilen (kan skriva över befintlig fil).
cp "$1" "$2"
# Anropar samma script igen med målfilen som enda argument.
"$0" "$2"
else
# Försöker hämta antal rader med wc -l och bearbeta resultatet med tr och cut.
n=`cat "$1" | wc -l | tr -s ' ' | cut -f2 -d' '`

# Loopar baklänges från sista raden till första.
while [ $n -gt 0 ]
do
# Sparar de första n raderna i en tillfällig fil.
head -$n "$1" > .inv1
# Lägger sista raden från den tillfälliga filen sist i resultatfilen.
tail -1 .inv1 >> .inv2
# Minskar räknaren med ett.
n=`expr $n - 1`
done

# Skriver tillbaka raderna i omvänd ordning till målfilen.
cp .inv2 "$1"
# Tar bort de tillfälliga filerna.
rm .inv1 .inv2
fi


# Övning 16

# Definierar en menyfunktion. Funktionen anropas inte i originalkoden.
meny()
{
echo "Unix-kommando"
echo "avsluta"
echo "upprepa n"
}

# Sparar aktuell katalog; variabeln används inte senare.
path=`pwd`
# Skapar eller tömmer historikfilen temp.
echo "" > temp

# Läser kommandot och resterande argument från användaren.
read cmd arg

# Upprepar kommandoloopen tills användaren skriver avsluta.
until [ "$cmd" = avsluta ]
do

# Kontrollerar om tidigare kommandon ska köras igen.
if [ "$cmd" = upprepa ]
then
# Hämtar de senaste n historikraderna med kommandoprefixet, tar bort prefixet och läser varje kommando.
grep '^\$ ' temp | tail -$arg | cut -c3- | while read c
do
# Visar kommandot som ska köras igen.
echo "\$ $c"
# Tolkar och kör tidigare kommando; tee visar och sparar utdata. Kör endast betrodda kommandon.
eval "$c" | tee -a temp
done

else
# Sparar kommandot i historiken med ett dollartecken som prefix.
echo "\$ $cmd $arg" >> temp
# Tolkar och kör användarens kommando och sparar utdata. eval kan köra godtyckliga kommandon.
eval "$cmd" $arg | tee -a temp
fi

# Läser kommandot och resterande argument från användaren.
read cmd arg
done

# Tar bort historikfilen när loopen avslutas.
rm temp
