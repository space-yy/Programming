// Övning 11 - Arrayer
#include <stdio.h>

int main(void) {
    int numbers[] = {10, 20, 30, 40, 50};
    size_t count = sizeof numbers / sizeof numbers[0];
    int sum = 0;
    for (size_t i = 0; i < count; i++) {
        printf("Index %zu: %d\n", i, numbers[i]);
        sum += numbers[i];
    }
    printf("Medelvärde: %.2f\n", (double)sum / count);
    return 0;
}
