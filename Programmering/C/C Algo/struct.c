// Övning 15 - Strukturer
#include <stdio.h>

struct User {
    char name[50];
    int id;
};

int main(void) {
    struct User user = {"Alex", 1001};
    // Punktoperatorn används för att komma åt strukturens medlemmar.
    printf("Namn: %s\nID: %d\n", user.name, user.id);
    return 0;
}
