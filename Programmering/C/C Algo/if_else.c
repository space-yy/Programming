// Övning 4 - If, else if och else
#include <stdio.h>

int main(void) {
    int number;
    printf("Ange ett heltal: ");
    if (scanf("%d", &number) != 1) {
        printf("Ogiltig inmatning.\n");
        return 1;
    }

    if (number > 0) {
        printf("Positivt tal.\n");
    } else if (number < 0) {
        printf("Negativt tal.\n");
    } else {
        printf("Talet är noll.\n");
    }
    return 0;
}
