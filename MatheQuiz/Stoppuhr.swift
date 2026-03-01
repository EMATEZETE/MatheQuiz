//
//  Stoppuhr.swift
//  MatheQuiz
//
//  Created by Matthias Pröschel on 20.02.26.
//

import Foundation

struct Stoppuhr {
    var zeit: Double = 0.0
    var laeuft: Bool = false

    mutating func start() {
        zeit = 0.0
        laeuft = true
    }

    mutating func stop() {
        laeuft = false
    }

    mutating func tick() {
        if laeuft {
            zeit += 0.01
        }
    }
}
