# Enkel kalkylator med fyra räknesätt.
# Kör: python 01_calculator.py

def main():
    try:
        # input returnerar text. float omvandlar texten till ett decimaltal.
        first = float(input("Ange första talet: "))
        operator = input("Ange operator (+, -, *, /): ").strip()
        second = float(input("Ange andra talet: "))
    except ValueError:
        print("Ange giltiga tal.")
        return

    # Villkoren avgör vilken beräkning som ska utföras.
    if operator == "+":
        result = first + second
    elif operator == "-":
        result = first - second
    elif operator == "*":
        result = first * second
    elif operator == "/":
        # Division med noll är inte tillåten.
        if second == 0:
            print("Kan inte dividera med noll.")
            return
        result = first / second
    else:
        print("Ogiltig operator.")
        return

    print(f"Resultat: {result:g}")


if __name__ == "__main__":
    main()
