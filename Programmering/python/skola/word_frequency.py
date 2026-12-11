# Räknar hur många gånger varje ord förekommer i en text.
# Kör: python 08_word_frequency.py
import re


def count_words(text):
    # Regex hämtar följder av ordtecken. casefold normaliserar versaler.
    words = re.findall(r"\b\w+\b", text.casefold())
    frequencies = {}
    for word in words:
        # get returnerar 0 om ordet inte finns i dictionaryn ännu.
        frequencies[word] = frequencies.get(word, 0) + 1
    return frequencies


def main():
    frequencies = count_words(input("Ange en mening: "))
    print(f"Antal ord: {sum(frequencies.values())}")
    # Sorterar alfabetiskt efter ordet, alltså dictionaryns nyckel.
    for word, count in sorted(frequencies.items()):
        print(f"{word}: {count}")


if __name__ == "__main__":
    main()
