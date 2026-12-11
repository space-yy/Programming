# Sorterar en lista med Bubble Sort utan den inbyggda sorteringsfunktionen.
# Kör: python 11_bubble_sort.py

def bubble_sort(numbers):
    # Kopierar listan så att den ursprungliga listan inte ändras.
    result = numbers.copy()
    for i in range(len(result) - 1):
        swapped = False
        # De största talen hamnar sist, så färre jämförelser behövs per varv.
        for j in range(len(result) - 1 - i):
            if result[j] > result[j + 1]:
                result[j], result[j + 1] = result[j + 1], result[j]
                swapped = True
        if not swapped:
            break  # Inga byten innebär att listan redan är sorterad.
    return result


def main():
    try:
        numbers = [int(value) for value in input("Ange heltal: ").split()]
    except ValueError:
        print("Ogiltigt heltal.")
        return
    print(f"Före: {numbers}")
    print(f"Efter: {bubble_sort(numbers)}")


if __name__ == "__main__":
    main()
