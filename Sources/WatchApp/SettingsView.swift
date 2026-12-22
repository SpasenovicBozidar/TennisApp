import SwiftUI

/// Einstellungen gelten für das nächste Match. Ein laufendes Match wird erst
/// nach Bestätigung beendet.
struct SettingsView: View {
    @EnvironmentObject private var store: MatchStore
    @Environment(\.dismiss) private var dismiss
    @State private var draft = MatchSettings()
    @State private var loaded = false
    @State private var confirmRestart = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Vorlagen") {
                    ForEach(MatchPreset.all) { preset in
                        Button {
                            let server = draft.firstServer
                            draft = preset.settings
                            draft.firstServer = server
                        } label: {
                            HStack {
                                Text(preset.name)
                                Spacer()
                                if sameRules(draft, preset.settings) {
                                    Image(systemName: "checkmark").foregroundStyle(.green)
                                }
                            }
                        }
                    }
                }

                Section("Match") {
                    Picker("Sätze", selection: $draft.bestOf) {
                        ForEach(MatchSettings.bestOfOptions, id: \.self) { n in
                            Text("Best of \(n)").tag(n)
                        }
                    }
                    Stepper(value: $draft.gamesPerSet, in: MatchSettings.gamesRange) {
                        Text("\(draft.gamesPerSet) Games/Satz")
                    }
                    Toggle("Golden Point", isOn: $draft.goldenPoint)
                }

                Section("Tiebreak") {
                    Toggle("Tiebreak", isOn: $draft.tiebreakEnabled)
                    if draft.tiebreakEnabled {
                        Stepper(value: $draft.tiebreakPoints, in: MatchSettings.tiebreakRange) {
                            Text("Bis \(draft.tiebreakPoints)")
                        }
                    }
                }

                Section("Entscheidungssatz") {
                    Picker("Modus", selection: $draft.decidingSet) {
                        ForEach(DecidingSetMode.allCases) { mode in
                            Text(mode.title).tag(mode)
                        }
                    }
                }

                Section("Aufschlag") {
                    Picker("Beginnt", selection: $draft.firstServer) {
                        Text("Ich").tag(Player.me)
                        Text("Gegner").tag(Player.opponent)
                    }
                }

                Section {
                    Button("Neues Match starten") {
                        if store.match.hasStarted && !store.state.isFinished {
                            confirmRestart = true
                        } else {
                            start()
                        }
                    }
                    .foregroundStyle(.green)
                } footer: {
                    Text("Änderungen gelten ab dem neuen Match.")
                }
            }
            .navigationTitle("Einstellungen")
        }
        .onAppear {
            if !loaded {
                draft = store.match.settings
                loaded = true
            }
        }
        .confirmationDialog("Laufendes Match beenden?", isPresented: $confirmRestart) {
            Button("Neues Match", role: .destructive) { start() }
            Button("Abbrechen", role: .cancel) {}
        }
    }

    private func start() {
        store.startNewMatch(with: draft)
        dismiss()
    }

    private func sameRules(_ a: MatchSettings, _ b: MatchSettings) -> Bool {
        var a = a
        a.firstServer = b.firstServer
        return a == b
    }
}
