import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var store: MatchStore
    @State private var showSettings = false

    var body: some View {
        NavigationStack {
            ScoreView()
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button {
                            store.undo()
                        } label: {
                            Image(systemName: "arrow.uturn.backward")
                        }
                        .disabled(!store.match.canUndo)
                        .accessibilityLabel("Rückgängig")
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            showSettings = true
                        } label: {
                            Image(systemName: "gearshape")
                        }
                        .accessibilityLabel("Einstellungen")
                    }
                }
                .sheet(isPresented: $showSettings) {
                    SettingsView()
                }
        }
    }
}

struct ScoreView: View {
    @EnvironmentObject private var store: MatchStore

    var body: some View {
        let state = store.state
        VStack(spacing: 3) {
            PlayerPanel(player: .me, state: state, tint: .green) {
                store.score(.me)
            }
            MiddleBar(state: state, canSwapServer: !store.match.hasStarted) {
                store.toggleFirstServer()
            }
            PlayerPanel(player: .opponent, state: state, tint: .blue) {
                store.score(.opponent)
            }
        }
        .overlay {
            if state.changeEnds {
                Text("↔ Seitenwechsel")
                    .font(.system(.footnote, design: .rounded).weight(.bold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(.orange))
                    .foregroundStyle(.black)
                    .allowsHitTesting(false)
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .overlay {
            if state.isFinished {
                MatchOverView()
            }
        }
        .animation(.easeOut(duration: 0.2), value: state.changeEnds)
        .ignoresSafeArea(edges: .bottom)
    }
}

/// Eine Hälfte des Bildschirms: Antippen gibt diesem Spieler den Punkt.
struct PlayerPanel: View {
    let player: Player
    let state: ScoreState
    let tint: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(alignment: .center, spacing: 6) {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 4) {
                        Circle()
                            .fill(.yellow)
                            .frame(width: 8, height: 8)
                            .opacity(state.server == player && !state.isFinished ? 1 : 0)
                        Text(player.name)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    HStack(spacing: 5) {
                        ForEach(Array(state.completedSets.enumerated()), id: \.offset) { _, set in
                            Text(set.displayText(for: player))
                                .foregroundStyle(set.winner == player ? .primary : .secondary)
                        }
                        Text("\(state.games[player.rawValue])")
                            .foregroundStyle(tint)
                    }
                    .font(.system(.body, design: .rounded).weight(.semibold))
                    .monospacedDigit()
                }
                Spacer(minLength: 0)
                Text(state.pointText(for: player))
                    .font(.system(size: 40, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
            }
            .padding(.horizontal, 10)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(RoundedRectangle(cornerRadius: 12).fill(tint.opacity(0.22)))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(state.isFinished)
        .accessibilityLabel("Punkt für \(player.name)")
    }
}

struct MiddleBar: View {
    let state: ScoreState
    let canSwapServer: Bool
    let swapServer: () -> Void

    var body: some View {
        Group {
            if canSwapServer {
                Button(action: swapServer) {
                    Label("Aufschlag tauschen", systemImage: "arrow.up.arrow.down")
                        .font(.caption2)
                }
                .buttonStyle(.plain)
                .foregroundStyle(.yellow)
            } else {
                Text(state.statusText ?? "Satz \(state.currentSetNumber)")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(state.statusText == nil ? .secondary : .primary)
            }
        }
        .frame(height: 16)
    }
}

struct MatchOverView: View {
    @EnvironmentObject private var store: MatchStore

    var body: some View {
        let state = store.state
        VStack(spacing: 8) {
            Text(state.winner == .me ? "Match gewonnen" : "Match verloren")
                .font(.headline)
            Text(state.completedSets
                .map { "\($0.displayText(for: .me)):\($0.displayText(for: .opponent))" }
                .joined(separator: "  "))
                .font(.system(.body, design: .rounded))
                .monospacedDigit()
            Button("Neues Match") { store.restart() }
                .tint(.green)
            Button("Rückgängig") { store.undo() }
                .font(.footnote)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.black.opacity(0.9))
    }
}
