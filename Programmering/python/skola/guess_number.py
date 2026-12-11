# Ett spel där användaren försöker gissa ett slumpmässigt tal.
# Kör: python 04_guess_number.py
import random


def play(secret):
    attempts = 0
    # Loopen fortsätter tills rätt tal anges eller användaren avslutar.
    while True:
        answer = input("Gissa ett tal mellan 1 och 100 (q för att avsluta): ")
        if answer.lower() == "q":
            print("Spelet avslutas.")
            break
        try:
            guess = int(answer)
        except ValueError:
            print("Ange ett heltal.")
            continue
        if not 1 <= guess <= 100:
            print("Talet måste vara mellan 1 och 100.")
            continue

        # Endast giltiga gissningar räknas som försök.
        attempts += 1
        if guess < secret:
            print("För lågt!")
        elif guess > secret:
            print("För högt!")
        else:
            print(f"Rätt! Antal försök: {attempts}")
            break


if __name__ == "__main__":
    play(random.randint(1, 100))
