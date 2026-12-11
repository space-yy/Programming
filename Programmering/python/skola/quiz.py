# Enkel frågesport med frågor och svar i en lista av dictionaries.
# Kör: python 13_quiz.py

def main():
    questions = [
        {"question": "Vad heter Pythons heltalstyp?", "answer": "int"},
        {"question": "Vilket nyckelord definierar en funktion?", "answer": "def"},
        {"question": "Vad är 3 * 4?", "answer": "12"},
        {"question": "Vilket nyckelord avslutar en loop?", "answer": "break"},
    ]
    score = 0
    for question in questions:
        # strip tar bort omgivande blanktecken och casefold normaliserar versaler.
        answer = input(question["question"] + " ").strip().casefold()
        if answer == question["answer"]:
            score += 1
            print("Rätt!")
        else:
            print(f"Fel. Rätt svar: {question['answer']}")
    print(f"Poäng: {score}/{len(questions)}")
    print(f"Resultat: {score / len(questions) * 100:.0f} %")


if __name__ == "__main__":
    main()
