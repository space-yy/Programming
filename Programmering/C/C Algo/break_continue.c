// Övning 10 - Break och continue
#include <stdio.h>

int main(void) {
    for (int i = 1; i <= 10; i++) {
        if (i == 8) {
            break;
        }
        if (i % 2 == 0) {
            continue;
        }
        printf("%d\n", i);
    }
    return 0;
}
