# Skriver ut multiplikationstabellen för ett valt tal.
# Kör: python 05_multiplication_table.py

def main():
    try:
        number = int(input("Ange ett heltal: "))
    except ValueError:
        print("Ogiltigt heltal.")
        return

    # range(1, 11) ger talen 1 till 10. Slutvärdet ingår inte.
    for multiplier in range(1, 11):
        result = number * multiplier
        print(f"{number} x {multiplier} = {result}")


if __name__ == "__main__":
    main()
