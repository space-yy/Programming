// Övning 8 - For-loop
#include <stdio.h>

int main(void) {
    int sum = 0;
    for (int i = 1; i <= 10; i++) {
        printf("%d\n", i);
        sum += i;
    }
    printf("Summa: %d\n", sum);
    return 0;
}
