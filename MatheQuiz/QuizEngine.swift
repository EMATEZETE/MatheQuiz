//
//  QuizEngine.swift
//  MatheQuiz
//
//  Created by Matthias Pröschel on 01.03.26.
//

// MARK: - QuizEngine

struct QuizEngine {

    let rechenart: Rechenart
    let schwierigkeitsgrad: Schwierigkeitsgrad

    private(set) var fragen: [Frage] = []
    private(set) var aktuellerIndex: Int = 0
    private(set) var spielstand: Spielstand = Spielstand()

    // Neue Runde starten
    mutating func starteNeueRunde(anzahlFragen: Int = 10) {
        fragen = erstelleFragenRunde(
            anzahl: anzahlFragen,
            rechenart: rechenart,
            schwierigkeitsgrad: schwierigkeitsgrad
        )
        aktuellerIndex = 0
        spielstand = Spielstand()
    }

    // Aktuelle Frage (oder nil)
    func aktuelleFrage() -> Frage? {
        if aktuellerIndex < fragen.count {
            return fragen[aktuellerIndex]
        }
        return nil
    }

    // Antworten zur aktuellen Frage
    func antwortMoeglichkeiten() -> [Int] {
        guard let frage = aktuelleFrage() else { return [] }
        return erstelleAntwortMoeglichkeiten(fuer: frage)
    }

    // Antwort bewerten und weiter
    mutating func beantworte(auswahl: Int) {
        guard let frage = aktuelleFrage() else { return }

        if istAntwortRichtig(frage: frage, antwort: auswahl) {
            spielstand.richtigeAntwort()
        } else {
            spielstand.falscheAntwort()
        }

        aktuellerIndex += 1
    }

    // Runde vorbei?
    func istRundeBeendet() -> Bool {
        aktuellerIndex >= fragen.count
    }
}

// Namen für UI
extension Rechenart {
    func name() -> String {
        switch self {
        case .addition:
            return "Addition"
        case .subtraktion:
            return "Subtraktion"
        case .multiplikation:
            return "Multiplikation"
        case .division:
            return "Division"
        }
    }
}

// Namen für UI
extension Schwierigkeitsgrad {
    func name() -> String {
        switch self {
        case .leicht:
            return "Leicht (0–9)"
        case .mittel:
            return "Mittel (0–99)"
        case .schwer:
            return "Schwer (0–999)"
        }
    }
}
