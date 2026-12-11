// Övning 1 - Variabler och datatyper
#include <stdio.h>

int main(void) {

    int age = 25;
    double height = 1.80;
    char grade = 'A';
    const char name[] = "Alex";

    printf("Namn: %s, ålder: %d, längd: %.2f, betyg: %c\n", name, age, height, grade);
    return 0;
}
