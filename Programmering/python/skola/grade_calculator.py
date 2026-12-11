# Omvandlar poäng mellan 0 och 100 till ett exempelbetyg.
# Betygsgränserna är valda för övningen, inte en officiell betygsskala.
# Kör: python 03_grade_calculator.py

def calculate_grade(score):
    # Villkoren testas uppifrån. Första matchningen returneras.
    if score >= 90:
        return "A"
    elif score >= 80:
        return "B"
    elif score >= 70:
        return "C"
    elif score >= 60:
        return "D"
    elif score >= 50:
        return "E"
    return "F"


def main():
    try:
        score = int(input("Ange poäng (0-100): "))
    except ValueError:
        print("Ange ett heltal.")
        return

    if not 0 <= score <= 100:
        print("Poängen måste vara mellan 0 och 100.")
        return

    print(f"Betyg: {calculate_grade(score)}")


if __name__ == "__main__":
    main()
