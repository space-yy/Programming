// Övning 9 - Do-while-loop
#include <stdio.h>

int main(void) {
    int choice;
    do {
        printf("1. Visa meddelande\n0. Avsluta\nAnge val: ");
        if (scanf("%d", &choice) != 1) {
            printf("Ogiltig inmatning.\n");
            return 1;
        }
        if (choice == 1) {
            printf("Hej!\n");
        } else if (choice != 0) {
            printf("Ogiltigt val.\n");
        }
    } while (choice != 0);
    return 0;
}
