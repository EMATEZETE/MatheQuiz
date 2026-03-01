//
//  ContentView.swift
//  MatheQuiz
//
//  Created by Matthias Pröschel on 18.02.26.
//

import SwiftUI
import Combine

struct ContentView: View {

    // MARK: - Spielzustand

    // Startmenü
    @State private var engine: QuizEngine? = nil

    // Auswahl im Startmenü
    @State private var rechenart: Rechenart = .addition
    @State private var schwierigkeitsgrad: Schwierigkeitsgrad = .leicht

    // Antwortoptionen zur aktuellen Frage
    @State private var optionen: [Int] = []

    // Feedback und Sperre
    @State private var feedbackText: String = ""
    @State private var buttonsGesperrt: Bool = false

    // Farb-Markierung (Rot/Grün)
    @State private var ausgewaehlteAntwort: Int? = nil
    @State private var zeigeFarben: Bool = false

    // Stoppuhr
    @State private var stoppuhr = Stoppuhr()

    // Timer-Takt für die Stoppuhr
    private let ticker = Timer.publish(every: 0.01, on: .main, in: .common).autoconnect()

    var body: some View {

        VStack(spacing: 20) {

            Text("Mathe-Quiz")
                .font(.largeTitle)
                .bold()
                .padding(.bottom, 10)

            // MARK: - Auswahl (Start)

            if engine == nil {

                GroupBox("Einstellungen") {

                    VStack(alignment: .leading, spacing: 16) {

                        Text("Rechenart")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                        Picker("Rechenart", selection: $rechenart) {
                            Text(rechenartLabel(.addition)).tag(Rechenart.addition)
                            Text(rechenartLabel(.subtraktion)).tag(Rechenart.subtraktion)
                            Text(rechenartLabel(.multiplikation)).tag(Rechenart.multiplikation)
                            Text(rechenartLabel(.division)).tag(Rechenart.division)
                        }
                        .pickerStyle(.segmented)

                        Text("Schwierigkeit")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                        Picker("Schwierigkeit", selection: $schwierigkeitsgrad) {
                            Text(schwierigkeitLabel(.leicht)).tag(Schwierigkeitsgrad.leicht)
                            Text(schwierigkeitLabel(.mittel)).tag(Schwierigkeitsgrad.mittel)
                            Text(schwierigkeitLabel(.schwer)).tag(Schwierigkeitsgrad.schwer)
                        }
                        .pickerStyle(.menu)

                        Button("Start") {
                            startGame()
                        }
                        .buttonStyle(.borderedProminent)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 6)
                    }
                    .padding(.vertical, 6)
                }
                .frame(maxWidth: 420)
                .padding(.horizontal)

            } else {

                // MARK: - Quiz

                if let frage = engine?.aktuelleFrage() {

                    let frageNummer = (engine?.aktuellerIndex ?? 0) + 1
                    let gesamt = engine?.fragen.count ?? 0

                    Text("\(frage.zahl1) \(frage.rechenart.zeichen()) \(frage.zahl2) = ?")
                        .font(.title)

                    // Antwortbuttons
                    VStack(spacing: 10) {

                        ForEach(optionen, id: \.self) { option in

                            let richtigeAntwort = frage.loesung
                            let istRichtig = (option == richtigeAntwort)
                            let istGewaehlteFalsche = (option == ausgewaehlteAntwort && option != richtigeAntwort)

                            // Farben nur nach einer Auswahl zeigen
                            let rahmenFarbe: Color =
                                (zeigeFarben && istRichtig) ? .green :
                                (zeigeFarben && istGewaehlteFalsche) ? .red :
                                .clear

                            let hintergrundFarbe: Color =
                                (zeigeFarben && istRichtig) ? Color.green.opacity(0.2) :
                                (zeigeFarben && istGewaehlteFalsche) ? Color.red.opacity(0.2) :
                                .clear

                            AntwortButton(
                                text: "\(option)",
                                istGesperrt: buttonsGesperrt,
                                hintergrund: hintergrundFarbe,
                                rahmen: rahmenFarbe
                            ) {
                                antworte(option: option, richtigeAntwort: richtigeAntwort)
                            }
                        }
                    }
                    .padding(.horizontal)

                    // Feedback (Platz reserviert)
                    Text(feedbackText.isEmpty ? " " : feedbackText)
                        .font(.headline)
                        .padding(.top, 6)
                        .frame(height: 28)

                    // Fortschritt
                    Text("Frage \(frageNummer) von \(gesamt)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    ProgressView(value: Double(frageNummer), total: Double(max(gesamt, 1)))
                        .padding(.horizontal)

                    // Punkte und Zeit
                    Text("Punkte: \(engine?.spielstand.punkte ?? 0)")
                        .padding(.top, 4)

                    Text("Zeit: \(String(format: "%.3f", stoppuhr.zeit)) s")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    // Abbruch
                    Button("Spiel abbrechen") {
                        resetGame()
                    }
                    .buttonStyle(.bordered)
                    .tint(.red)
                    .padding(.top, 8)

                } else {

                    // MARK: - Ergebnis

                    let punkte = engine?.spielstand.punkte ?? 0

                    VStack(spacing: 12) {

                        Text("Runde beendet!")
                            .font(.title2)

                        Text(bewertungstext(punkte: punkte))
                            .font(.headline)

                        Text("Punktestand: \(punkte) von 10")

                        Text("Benötigte Zeit: \(String(format: "%.3f", stoppuhr.zeit)) s")
                            .foregroundStyle(.secondary)

                        Button("Neu starten") {
                            resetGame()
                        }
                        .buttonStyle(.borderedProminent)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 6)
                    }
                    .frame(maxWidth: 420)
                    .padding(.horizontal)
                    .onAppear {
                        stoppuhr.stop()
                    }
                }
            }
        }
        .padding()
        .onReceive(ticker) { _ in
            stoppuhr.tick()
        }
    }

    // MARK: - Spielsteuerung

    // Runde starten
    private func startGame() {
        var neueEngine = QuizEngine(rechenart: rechenart, schwierigkeitsgrad: schwierigkeitsgrad)
        neueEngine.starteNeueRunde()
        engine = neueEngine

        optionen = engine?.antwortMoeglichkeiten() ?? []
        feedbackText = ""
        buttonsGesperrt = false
        ausgewaehlteAntwort = nil
        zeigeFarben = false

        stoppuhr.start()
    }

    // Zurück zum Start
    private func resetGame() {
        engine = nil
        optionen = []
        feedbackText = ""
        buttonsGesperrt = false
        ausgewaehlteAntwort = nil
        zeigeFarben = false

        stoppuhr.stop()
        stoppuhr.zeit = 0.0
    }

    // Antwort verarbeiten
    private func antworte(option: Int, richtigeAntwort: Int) {

        if buttonsGesperrt { return }

        ausgewaehlteAntwort = option
        zeigeFarben = true

        if option == richtigeAntwort {
            feedbackText = "✅ Richtig"
        } else {
            feedbackText = "❌ Falsch"
        }

        buttonsGesperrt = true

        // Kurze Pause, dann nächste Frage
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) {

            if var e = engine {
                e.beantworte(auswahl: option)
                engine = e
            }

            optionen = engine?.antwortMoeglichkeiten() ?? []
            feedbackText = ""
            buttonsGesperrt = false
            ausgewaehlteAntwort = nil
            zeigeFarben = false

            if engine?.aktuelleFrage() == nil {
                stoppuhr.stop()
            }
        }
    }

    // MARK: - Text-Helfer

    // Labels für Rechenart
    private func rechenartLabel(_ art: Rechenart) -> String {
        switch art {
        case .addition: return "Addition"
        case .subtraktion: return "Subtraktion"
        case .multiplikation: return "Multiplikation"
        case .division: return "Division"
        }
    }

    private func schwierigkeitLabel(_ grad: Schwierigkeitsgrad) -> String {
        switch grad {
        case .leicht: return "Leicht (0–9)"
        case .mittel: return "Mittel (0–99)"
        case .schwer: return "Schwer (0–999)"
        }
    }

    // Text für Ergebnis
    private func bewertungstext(punkte: Int) -> String {
        if punkte >= 4 { return "🏆 Sehr stark!" }
        if punkte >= 2 { return "👍 Gut gemacht!" }
        if punkte >= 0 { return "🙂 Solide – weiter üben!" }
        return "💪 Nicht aufgeben – nochmal!"
    }
}
