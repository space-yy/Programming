// Bibliotek som jag använder för att programmet ska fungera:
// stdio.h för utskrifter och inmatning med printf, puts och fgets.
// errno.h för att kontrollera fel vid omvandling från sträng till heltal.
// limits.h för att kontrollera att talet ligger inom gränserna för int.
// ctype.h för att kunna identifiera mellanslag och radbrytningar med isspace.
// string.h för att jämföra studenternas namn med strcmp och hitta radbrytningar med strcspn.
// stdlib.h för att omvandla strängar till heltal med strtoll och sortera registret med qsort.
#include <stdio.h>
#include <errno.h>
#include <limits.h>
#include <ctype.h>
#include <string.h>
#include <stdlib.h>

// Sätter en gräns på hur många studenter som kan registreras.
#define MAX_STUDENTS 100


// Använder struct för att kunna samla studentens ID och namn
// under samma datatyp istället för att ha separata arrayer.
// typedef gör att jag kan använda Student som datatyp.

typedef struct {
    // ID ska vara ett heltal.
    int id;

    // Plats för 79 bytes text, sista platsen behövs för \0.
    char name[80];
} Student;


// Ville skapa en separat funktion för inmatningen eftersom
// jag behöver kontrollera heltal på flera ställen i programmet.
// static gör att funktionen endast kan användas i denna källfil.
// Använder en pekare till number för att kunna ändra värdet
// på variabeln som skickas in.
//
// 1 = giltig inmatning
// 0 = inläsningen avslutades eller misslyckades
// -1 = ogiltig inmatning

static int read_number(const char *prompt, int *number) {

    // line lagrar inmatningen och end används för att se
    // var omvandlingen från sträng till heltal tar slut.
    char line[128], *end;

    printf("%s", prompt);

    // fgets läser från stdin (standard input).
    // sizeof för att inte läsa in mer än vad arrayen rymmer.
    if (!fgets(line, sizeof line, stdin)) return 0;

    // Nollställer errno så att gamla fel inte påverkar nästa kontroll.
    errno = 0;

    // strtoll = string to long long.
    // 10 står för decimala talsystemet.
    // &end behövs för att veta var omvandlingen avslutades.
    long long value = strtoll(line, &end, 10);

    // Kontrollerar att omvandlingen lyckades och att talet
    // inte är för stort eller för litet för en int.
    // ERANGE innebär här att talet är utanför tillåtet intervall
    // för long long.
    if (end == line || errno == ERANGE || value < INT_MIN || value > INT_MAX) return -1;

    // Hoppar över mellanslag och radbrytningar som kan finnas
    // efter talet. end++ flyttar pekaren till nästa tecken.
    while (isspace((unsigned char)*end)) end++;

    // Om det finns andra tecken kvar är inmatningen ogiltig.
    // Exempelvis om användaren skriver 123abc.
    if (*end) return -1;

    // Omvandlar till int och sparar värdet på adressen
    // som number pekar på.
    *number = (int)value;

    return 1;
}


// Använder linjär sökning eftersom registret inte är så stort.
// Går igenom studenterna en i taget tills rätt ID hittas.
// const för att inte kunna ändra studenternas information här.

static int find_student(const Student students[], int count, int id) {

    // Börjar på index 0 och går igenom registrerade studenter.
    for (int i = 0; i < count; i++) {
        // Returnerar positionen i arrayen om ID matchar.
        if (students[i].id == id) return i;}

    // -1 eftersom studenten inte hittades och arrayen börjar på 0.
    return -1;
}


// Behöver denna funktion för att qsort ska veta vad den
// ska jämföra när studenterna sorteras.
// void * är en generell pekare utan någon specifik datatyp.

static int compare_names(const void *a, const void *b) {
    // Gör om pekarna till Student-pekare för att komma åt namnen.
    const Student *first = a;
    const Student *second = b;
    // strcmp jämför två strängar.
    // Negativt värde = första strängen kommer före den andra.
    // 0 = strängarna är lika.
    // Positivt värde = första strängen kommer efter den andra.
    // -> används för att komma åt innehållet i en struct via en pekare.
    return strcmp(first->name, second->name);
}


int main(void) {

    // Skapar en array av typen Student med plats för 100 studenter.
    Student students[MAX_STUDENTS];

    // Håller reda på antalet registrerade studenter och används
    // även för att veta var nästa student ska sparas.
    int count = 0;

    // Vill att menyn ska visas efter varje utförd åtgärd.
    // Använder därför while(1) tills användaren väljer att avsluta.
    while (1) {

        // choice för menyval och id för studentens ID.
        int choice, id;

        puts("\nSTUDENTREGISTER\n1. Lägg till\n2. Lista\n3. Sök ID\n4. Sortera\n5. Ta bort\n0. Avsluta");

        // Skickar med minnesadressen till choice med & så att
        // read_number kan spara användarens inmatning där.
        // result används för att kontrollera om inmatningen lyckades.
        int result = read_number("Val: ", &choice);

        if (result == 0) break;
        // continue gör att jag går tillbaka till början av loopen
        // istället för att fortsätta med ett ogiltigt menyval.
        if (result < 0) { puts("Ogiltigt val."); continue; }
        // Använder switch istället för flera if-else
        // eftersom jag har flera fasta alternativ i menyn.
        switch (choice) {

        case 1:
            // Måste först kontrollera att det finns plats i registret.
            if (count == MAX_STUDENTS) { puts("Registret är fullt."); break; }
            // Kontrollerar att ID är ett giltigt heltal, större än 0
            // och att samma ID inte redan finns i registret.
            // || betyder OR, det räcker alltså att ett villkor stämmer.
            if (read_number("Student-ID: ", &id) != 1 || id <= 0 || find_student(students, count, id) >= 0) {
                puts("Ogiltigt eller upptaget ID."); break;
            }

            printf("Namn: ");
            // Använder fgets istället för scanf för att kunna
            // läsa in hela namn som innehåller mellanslag.
            if (!fgets(students[count].name, sizeof students[count].name, stdin)) return 0;
            
            // fgets sparar även radbrytningen.
            // Använder strcspn för att hitta den och ersätta den
            // med \0 som markerar slutet på en sträng.
            students[count].name[strcspn(students[count].name, "\n")] = '\0';
            // Kontrollerar om strängen är tom.
            if (!students[count].name[0]) { puts("Namn saknas."); break; }

            // Sparar ID på nästa lediga plats och ökar sedan count med 1.
            students[count++].id = id;

            puts("Student registrerad.");
            break;

        case 2:

            // !count innebär att count är 0.
            if (!count) puts("Registret är tomt.");

            // Loopar igenom alla registrerade studenter.
            // %d för heltal och %s för strängar.
            for (int i = 0; i < count; i++) printf("%d: %s\n", students[i].id, students[i].name);
            break;

        case 3:
        case 5: {
            // Både sökning och borttagning kräver att jag söker
            // efter studentens ID. Lägger därför dessa i samma
            // kodblock för att slippa upprepa koden.
            if (read_number("Student-ID: ", &id) != 1) { puts("Ogiltigt ID."); break; }

            // Sparar positionen där studenten hittades i arrayen.
            int index = find_student(students, count, id);

            // Om index är -1 finns inte studenten.
            if (index < 0) { puts("Studenten hittades inte."); break; }

            // Om användaren valt 3 behöver jag bara skriva ut studenten.
            if (choice == 3) printf("%d: %s\n", students[index].id, students[index].name);

            else {

                // För att ta bort en student flyttar jag alla
                // efterföljande studenter ett steg åt vänster.
                // Annars hade jag fått en tom plats mitt i arrayen.
                for (int i = index; i < count - 1; i++) students[i] = students[i + 1];

                // Minskar count eftersom en student har tagits bort.
                count--;

                puts("Student borttagen.");
            }

            break;
        }

        case 4:
            // Använder qsort istället för att skriva en egen sorteringsalgoritm.
            // students = arrayen som ska sorteras.
            // count = antal element.
            // sizeof students[0] = storleken på ett element i bytes.
            // compare_names = hur elementen ska jämföras.
            // size_t används för storlekar och antal element.
            qsort(students, (size_t)count, sizeof students[0], compare_names);

            puts("Registret sorterat.");
            break;

        case 0:

            // Avslutar hela programmet istället för bara switch-satsen.
            return 0;

        default:

            // Körs om inget av alternativen ovan matchar.
            puts("Ogiltigt val.");
        }
    }

    return 0;
}