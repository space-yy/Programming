# Beräknar summa, medelvärde, minsta och största tal i en lista.
# Kör: python 06_list_statistics.py

def main():
    text = input("Ange heltal separerade med mellanslag: ")
    try:
        # split delar texten i ord. List comprehension omvandlar varje ord.
        numbers = [int(value) for value in text.split()]
    except ValueError:
        print("Alla värden måste vara heltal.")
        return

    # En tom lista kan inte användas med min, max eller division med len.
    if not numbers:
        print("Listan är tom.")
        return

    print(f"Antal: {len(numbers)}")
    print(f"Summa: {sum(numbers)}")
    print(f"Medelvärde: {sum(numbers) / len(numbers):.2f}")
    print(f"Minsta: {min(numbers)}")
    print(f"Största: {max(numbers)}")
    print(f"Sorterad lista: {sorted(numbers)}")


if __name__ == "__main__":
    main()
