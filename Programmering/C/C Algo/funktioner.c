// Övning 13 - Funktioner och returvärden
#include <stdio.h>

int add(int first, int second) {
    return first + second;
}

int main(void) {
    int result = add(10, 5);
    printf("Summa: %d\n", result);
    return 0;
}
