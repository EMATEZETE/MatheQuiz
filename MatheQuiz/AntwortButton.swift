//
//  AntwortButton.swift
//  MatheQuiz
//
//  Created by Matthias Pröschel on 20.02.26.
//

import SwiftUI

struct AntwortButton: View {
    let text: String
    let istGesperrt: Bool
    let hintergrund: Color
    let rahmen: Color
    let action: () -> Void

    var body: some View {
        Button(text) { action() }
            .buttonStyle(.borderedProminent)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .disabled(istGesperrt)
            .background(
                RoundedRectangle(cornerRadius: 10).fill(hintergrund)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10).stroke(rahmen, lineWidth: 3)
            )
    }
}
