// Övning 14 - Pekare
#include <stdio.h>

void increment(int *value) {
    (*value)++;
}

int main(void) {
    int number = 10;
    int *pointer = &number;
    printf("Före: %d\n", *pointer);
    increment(pointer);
    // * hämtar värdet på adressen som pekaren innehåller.
    printf("Efter: %d\n", number);
    return 0;
}
