# Omvandlar temperatur mellan Celsius och Fahrenheit.
# Kör: python 02_temperature_converter.py

def celsius_to_fahrenheit(temperature):
    return temperature * 9 / 5 + 32


def fahrenheit_to_celsius(temperature):
    return (temperature - 32) * 5 / 9


def main():
    print("1. Celsius till Fahrenheit\n2. Fahrenheit till Celsius")
    choice = input("Val: ")
    if choice not in ("1", "2"):
        print("Ogiltigt val.")
        return

    try:
        temperature = float(input("Temperatur: "))
    except ValueError:
        print("Ogiltig temperatur.")
        return

    # Funktionerna returnerar det omvandlade värdet till huvudprogrammet.
    if choice == "1":
        print(f"{celsius_to_fahrenheit(temperature):.2f} F")
    else:
        print(f"{fahrenheit_to_celsius(temperature):.2f} C")


if __name__ == "__main__":
    main()
