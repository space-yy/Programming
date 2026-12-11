#include <stdio.h>
#include <stdlib.h>
#include <errno.h>
#include <limits.h>
#include <ctype.h>
#include <string.h>

#define MAX_PRODUCTS 100
#define MAX_VALUE 1000000


typedef struct {
    int id;
    char name[80];
    int price;
    int quantity;
} Product;

static int read_number(const char *prompt, int *number) {
    char line[128], *end;
    printf("%s", prompt);
    if (!fgets(line, sizeof line, stdin)) return 0;
    errno = 0;
    long long value = strtoll(line, &end, 10);
    if (end == line || errno == ERANGE || value < INT_MIN || value > INT_MAX) return -1;
    while (isspace((unsigned char)*end)) end++;
    if (*end) return -1;
    *number = (int)value;
    return 1;
}

static int find_product(const Product products[], int count, int id) {
    for (int i = 0; i < count; i++) if (products[i].id == id) return i;
    return -1;
}

static void print_product(const Product *product) {
    printf("%d: %s | Pris: %d kr | Antal: %d\n", product->id, product->name, product->price, product->quantity);
}

int main(void) {
    Product products[MAX_PRODUCTS];
    int count = 0;
    while (1) {
        int choice, id;
        puts("\nLAGERHANTERING\n1. Lägg till\n2. Lista\n3. Sök\n4. Ändra lagersaldo\n5. Ta bort\n6. Lagervärde\n0. Avsluta");
        int result = read_number("Val: ", &choice);
        if (!result) break;
        if (result < 0) { puts("Ogiltigt val."); continue; }
        switch (choice) {
        case 1: {
            Product product;
            if (count == MAX_PRODUCTS) { puts("Lagret är fullt."); break; }
            if (read_number("Produkt-ID: ", &product.id) != 1 || product.id <= 0 || find_product(products, count, product.id) >= 0) {
                puts("Ogiltigt eller upptaget ID."); break;
            }
            printf("Produktnamn: ");
            if (!fgets(product.name, sizeof product.name, stdin)) return 0;
            product.name[strcspn(product.name, "\n")] = '\0';
            if (!product.name[0] || read_number("Pris i hela kronor: ", &product.price) != 1 || product.price < 0 || product.price > MAX_VALUE ||
                read_number("Antal: ", &product.quantity) != 1 || product.quantity < 0 || product.quantity > MAX_VALUE) {
                puts("Ogiltiga produktuppgifter."); break;
            }
            products[count++] = product;
            puts("Produkt registrerad.");
            break;
        }
        case 2:
            if (!count) puts("Lagret är tomt.");
            for (int i = 0; i < count; i++) print_product(&products[i]);
            break;
        case 3:
        case 4:
        case 5: {
            if (read_number("Produkt-ID: ", &id) != 1) { puts("Ogiltigt ID."); break; }
            int index = find_product(products, count, id);
            if (index < 0) { puts("Produkten hittades inte."); break; }
            if (choice == 3) print_product(&products[index]);
            else if (choice == 4) {
                int quantity;
                if (read_number("Nytt antal: ", &quantity) != 1 || quantity < 0 || quantity > MAX_VALUE) { puts("Ogiltigt antal."); break; }
                products[index].quantity = quantity;
                puts("Lagersaldo uppdaterat.");
            } else {
                for (int i = index; i < count - 1; i++) products[i] = products[i + 1];
                count--;
                puts("Produkt borttagen.");
            }
            break;
        }
        case 6: {
            long long total = 0;
            for (int i = 0; i < count; i++) total += (long long)products[i].price * products[i].quantity;
            printf("Totalt lagervärde: %lld kr\n", total);
            break;
        }
        case 0: return 0;
        default: puts("Ogiltigt val.");
        }
    }
    return 0;
}
