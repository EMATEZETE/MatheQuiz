//
//  Spielstand.swift
//  MatheQuiz
//
//  Created by Matthias Pröschel on 01.03.26.
//

// MARK: - Spielstand

// Punktestand
struct Spielstand {
    var punkte: Int = 0

    mutating func richtigeAntwort() {
        punkte += 1
    }

    mutating func falscheAntwort() {
        punkte -= 1
    }
}
