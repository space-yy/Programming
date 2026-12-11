# Kontaktregister som sparas i en lokal JSON-fil.
# Kör: python 14_contact_book.py
# Filen contacts.json skapas i aktuell arbetskatalog när en ändring sparas.
import json
from pathlib import Path


FILE = Path("contacts.json")


def load_contacts():
    if not FILE.exists():
        return {}
    # with stänger filen automatiskt även om ett fel uppstår.
    with FILE.open(encoding="utf-8") as file:
        contacts = json.load(file)
    if not isinstance(contacts, dict) or not all(isinstance(value, str) for value in contacts.values()):
        raise ValueError("Kontaktfilen har fel format.")
    return contacts


def save_contacts(contacts):
    # JSON gör att dictionaryn kan läsas in igen nästa gång programmet startas.
    with FILE.open("w", encoding="utf-8") as file:
        json.dump(contacts, file, ensure_ascii=False, indent=4)


def main():
    try:
        contacts = load_contacts()
    except (OSError, ValueError):
        print("Kontaktfilen kunde inte läsas. Ingen data skrivs över.")
        return

    while True:
        print("\n1. Lägg till/ändra\n2. Lista\n3. Sök\n4. Ta bort\n0. Avsluta")
        choice = input("Val: ")
        if choice == "0":
            break
        if choice == "2":
            for name, phone in sorted(contacts.items()):
                print(f"{name}: {phone}")
            if not contacts:
                print("Inga kontakter.")
            continue
        if choice not in ("1", "3", "4"):
            print("Ogiltigt val.")
            continue

        name = input("Namn: ").strip().casefold()
        if not name:
            print("Namnet får inte vara tomt.")
            continue
        if choice == "3":
            print(contacts.get(name, "Kontakten hittades inte."))
            continue

        # Ändringen sparas först och används sedan i minnet.
        updated = contacts.copy()
        if choice == "1":
            phone = input("Telefonnummer: ").strip()
            if not phone:
                print("Telefonnumret får inte vara tomt.")
                continue
            updated[name] = phone
        elif name in updated:
            del updated[name]
        else:
            print("Kontakten hittades inte.")
            continue
        try:
            save_contacts(updated)
        except OSError:
            print("Kunde inte spara kontaktfilen.")
            continue
        contacts = updated
        print("Ändringen sparades.")


if __name__ == "__main__":
    main()
