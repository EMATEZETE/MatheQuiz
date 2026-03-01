//
//  QuizLogik.swift
//  MatheQuiz
//
//  Created by Matthias Pröschel on 18.02.26.
//

import Foundation

// MARK: - Rechenart

// Grundrechenarten
enum Rechenart {
    case addition
    case subtraktion
    case multiplikation
    case division
}

// Zeichen passend zur Rechenart
extension Rechenart {
    func zeichen() -> String {
        switch self {
        case .addition:
            return "+"
        case .subtraktion:
            return "–"
        case .multiplikation:
            return "×"
        case .division:
            return "÷"
        }
    }
}

// MARK: - Schwierigkeitsgrad

// Schwierigkeitsstufen
enum Schwierigkeitsgrad {
    case leicht
    case mittel
    case schwer

    // Zahlenbereich je nach Stufe
    func zahlenbereich() -> ClosedRange<Int> {
        switch self {
        case .leicht:
            return 0...9
        case .mittel:
            return 0...99
        case .schwer:
            return 0...999
        }
    }
}

// MARK: - Datenmodell: Frage

// Eine Mathe-Frage
struct Frage {
    let zahl1: Int
    let zahl2: Int
    let rechenart: Rechenart

    // Lösung wird berechnet
    var loesung: Int {
        switch rechenart {
        case .addition:
            return zahl1 + zahl2
        case .subtraktion:
            return zahl1 - zahl2
        case .multiplikation:
            return zahl1 * zahl2
        case .division:
            return zahl1 / zahl2
        }
    }
}

// MARK: - Zufall

// Zufallszahl im Bereich
func zufallszahl(in bereich: ClosedRange<Int>) -> Int {
    Int.random(in: bereich)
}

// Zufallsfrage erstellen
func erstelleZufallsFrage(
    rechenart: Rechenart,
    schwierigkeitsgrad: Schwierigkeitsgrad
) -> Frage {

    let bereich = schwierigkeitsgrad.zahlenbereich()
    var zahl1 = 0
    var zahl2 = 0

    switch rechenart {

    case .subtraktion:
        // Ergebnis soll nicht negativ sein und Zahlen sollen nicht gleich sein
        repeat {
            zahl1 = zufallszahl(in: bereich)
            zahl2 = zufallszahl(in: bereich)
            if zahl2 > zahl1 { swap(&zahl1, &zahl2) }
        } while zahl1 == zahl2

    case .division:
        // Kein Teilen durch 0 und Zahlen sollen nicht gleich sein
        // Außerdem: Ergebnis soll ganzzahlig sein
        repeat {
            // divisor darf nicht 0 sein
            let divisorBereich: ClosedRange<Int> = {
                if bereich.lowerBound == 0 { return 1...bereich.upperBound }
                return bereich
            }()

            zahl2 = zufallszahl(in: divisorBereich)

            // quotient so wählen, dass zahl1 ein Vielfaches von zahl2 ist
            let maxQuotient = max(1, bereich.upperBound / zahl2)

            // Wenn möglich, quotient >= 2, damit zahl1 != zahl2 wird
            let quotientBereich: ClosedRange<Int> = {
                if maxQuotient >= 2 { return 2...maxQuotient }
                return 1...maxQuotient
            }()

            let quotient = Int.random(in: quotientBereich)
            zahl1 = zahl2 * quotient

            // Falls trotz allem zahl1 == zahl2 (z.B. maxQuotient == 1),
            // dann nochmal neu würfeln
        } while zahl1 == zahl2 || zahl2 == 0

    case .addition, .multiplikation:
        // Zahlen sollen nicht gleich sein
        repeat {
            zahl1 = zufallszahl(in: bereich)
            zahl2 = zufallszahl(in: bereich)
        } while zahl1 == zahl2
    }

    return Frage(zahl1: zahl1, zahl2: zahl2, rechenart: rechenart)
}

// Runde mit mehreren Fragen
func erstelleFragenRunde(
    anzahl: Int,
    rechenart: Rechenart,
    schwierigkeitsgrad: Schwierigkeitsgrad
) -> [Frage] {

    var fragenListe: [Frage] = []

    for _ in 1...anzahl {
        let frage = erstelleZufallsFrage(
            rechenart: rechenart,
            schwierigkeitsgrad: schwierigkeitsgrad
        )
        fragenListe.append(frage)
    }

    return fragenListe
}

// Prüfen ob richtig
func istAntwortRichtig(frage: Frage, antwort: Int) -> Bool {
    antwort == frage.loesung
}

// 1 richtige + 3 falsche Antworten
func erstelleAntwortMoeglichkeiten(fuer frage: Frage) -> [Int] {

    let richtigeAntwort = frage.loesung
    var antworten: [Int] = [richtigeAntwort]

    while antworten.count < 4 {

        // Kleine Abweichung
        let abweichung = Int.random(in: -10...10)
        let falscheAntwort = richtigeAntwort + abweichung

        // Keine negativen Antworten
        if falscheAntwort >= 0,
           falscheAntwort != richtigeAntwort,
           !antworten.contains(falscheAntwort) {
            antworten.append(falscheAntwort)
        }
    }

    return antworten.shuffled()
}

