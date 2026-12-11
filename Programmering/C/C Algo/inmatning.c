// Övning 3 - Användarinmatning
#include <stdio.h>

int main(void) {
    int age;
    printf("Ange din ålder: ");
    if (scanf("%d", &age) != 1 || age < 0) {
        printf("Ogiltig ålder.\n");
        return 1;
    }
    printf("Du är %d år gammal.\n", age);
    return 0;
}
