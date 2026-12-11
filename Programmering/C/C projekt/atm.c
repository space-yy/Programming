#include <stdio.h>
#include <stdlib.h>
#include <errno.h>
#include <limits.h>
#include <ctype.h>

#define MAX_TRANSACTIONS 100
#define MAX_BALANCE 100000000LL


typedef struct {
    long long amount;
    long long balance;
} Transaction;

static int read_number(const char *prompt, long long *number) {
    char line[128], *end;
    printf("%s", prompt);
    if (!fgets(line, sizeof line, stdin)) return 0;
    errno = 0;
    long long value = strtoll(line, &end, 10);
    if (end == line || errno == ERANGE) return -1;
    while (isspace((unsigned char)*end)) end++;
    if (*end) return -1;
    *number = value;
    return 1;
}

int main(void) {
    long long balance = 1000;
    Transaction history[MAX_TRANSACTIONS];
    int count = 0;
    while (1) {
        long long choice, amount;
        puts("\nBANKOMAT (SIMULERING)\n1. Saldo\n2. Insättning\n3. Uttag\n4. Historik\n0. Avsluta");
        int result = read_number("Val: ", &choice);
        if (!result) break;
        if (result < 0) { puts("Ogiltigt val."); continue; }
        switch (choice) {
        case 1:
            printf("Saldo: %lld kr\n", balance);
            break;
        case 2:
        case 3:
            if (count == MAX_TRANSACTIONS) { puts("Historiken är full."); break; }
            if (read_number("Belopp i hela kronor: ", &amount) != 1 || amount <= 0) {
                puts("Ogiltigt belopp."); break;
            }
            if (choice == 3 && amount > balance) { puts("Otillräckligt saldo."); break; }
            if (choice == 2 && amount > MAX_BALANCE - balance) { puts("Saldogränsen överskrids."); break; }
            if (choice == 3) amount = -amount;
            balance += amount;
            history[count++] = (Transaction){amount, balance};
            printf("Transaktion genomförd. Saldo: %lld kr\n", balance);
            break;
        case 4:
            if (!count) puts("Inga transaktioner.");
            for (int i = 0; i < count; i++)
                printf("%d. %+lld kr | Saldo: %lld kr\n", i + 1, history[i].amount, history[i].balance);
            break;
        case 0: return 0;
        default: puts("Ogiltigt val.");
        }
    }
    return 0;
}
