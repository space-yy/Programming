// Övning 2 - Aritmetiska operatorer
#include <stdio.h>

int main(void) {
    int first = 10;
    int second = 3;

    printf("Addition: %d\n", first + second);
    printf("Subtraktion: %d\n", first - second);
    printf("Multiplikation: %d\n", first * second);
    printf("Division: %.2f\n", (double)first / second);
    printf("Rest: %d\n", first % second);
    return 0;
}
