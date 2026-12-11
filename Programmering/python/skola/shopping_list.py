# Interaktiv inköpslista med funktioner, listor och menyhantering.
# Kör: python 12_shopping_list.py

def show_items(items):
    if not items:
        print("Listan är tom.")
    # enumerate ger både index och värde. start=1 gör numreringen användarvänlig.
    for index, item in enumerate(items, start=1):
        print(f"{index}. {item}")


def main():
    items = []
    while True:
        print("\n1. Lägg till\n2. Visa\n3. Ta bort\n0. Avsluta")
        choice = input("Val: ")
        if choice == "1":
            item = input("Vara: ").strip()
            if item:
                items.append(item)
        elif choice == "2":
            show_items(items)
        elif choice == "3":
            show_items(items)
            try:
                index = int(input("Nummer att ta bort: ")) - 1
                # Kontrollerar index för att undvika att fel vara tas bort.
                if 0 <= index < len(items):
                    print(f"Borttagen: {items.pop(index)}")
                else:
                    print("Ogiltigt nummer.")
            except ValueError:
                print("Ange ett heltal.")
        elif choice == "0":
            break
        else:
            print("Ogiltigt val.")


if __name__ == "__main__":
    main()
