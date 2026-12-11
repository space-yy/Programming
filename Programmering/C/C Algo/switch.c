// Övning 6 - Switch och case
#include <stdio.h>

int main(void) {
    int choice;
    printf("1. Starta\n2. Inställningar\n0. Avsluta\nAnge val: ");
    if (scanf("%d", &choice) != 1) {
        printf("Ogiltig inmatning.\n");
        return 1;
    }
    switch (choice) {
        case 1:
            printf("Startar.\n");
            break;
        case 2:
            printf("Inställningar.\n");
            break;
        case 0:
            printf("Avslutar.\n");
            break;
        default:
            printf("Ogiltigt val.\n");
    }
    return 0;
}
