# Kontrollerar om en text är likadan framlänges och baklänges.
# Kör: python 07_palindrome.py

def is_palindrome(text):
    # Behåller bokstäver och siffror, och gör jämförelsen oberoende av versaler.
    cleaned = "".join(character for character in text.casefold() if character.isalnum())
    # [::-1] skapar en omvänd kopia av strängen.
    return bool(cleaned) and cleaned == cleaned[::-1]


def main():
    text = input("Ange en text: ")
    if is_palindrome(text):
        print("Texten är ett palindrom.")
    else:
        print("Texten är inte ett palindrom.")


if __name__ == "__main__":
    main()
