# Kontrollerar om ett heltal är ett primtal.
# Kör: python 09_prime_number.py
from math import isqrt


def is_prime(number):
    if number < 2:
        return False
    # En sammansatt siffra har minst en faktor upp till sin kvadratrot.
    for divisor in range(2, isqrt(number) + 1):
        # Modulo (%) ger resten vid division. Resten 0 innebär delbarhet.
        if number % divisor == 0:
            return False
    return True


def main():
    try:
        number = int(input("Ange ett heltal: "))
    except ValueError:
        print("Ogiltigt heltal.")
        return
    if is_prime(number):
        print(f"{number} är ett primtal.")
    else:
        print(f"{number} är inte ett primtal.")


if __name__ == "__main__":
    main()
