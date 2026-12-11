// Övning 5 - Jämförelser och logiska operatorer
#include <stdio.h>

int main(void) {
    int age = 20;
    int hasTicket = 1;
    int isStaff = 0;

    if ((age >= 18 && hasTicket == 1) || isStaff == 1) {
        printf("Tillträde beviljat.\n");
    } else {
        printf("Tillträde nekat.\n");
    }
    if (!isStaff) {
        printf("Personen är inte personal.\n");
    }
    return 0;
}
