// Övning 12 - Strängar
#include <stdio.h>
#include <string.h>

int main(void) {
    char name[64];
    printf("Ange ditt namn: ");
    if (fgets(name, sizeof name, stdin) == NULL) {
        return 1;
    }
    name[strcspn(name, "\n")] = '\0';
    printf("Hej %s!\n", name);
    printf("Antal byte i namnet: %zu\n", strlen(name));
    return 0;
}
