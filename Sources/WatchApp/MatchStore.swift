import Combine
import Foundation
import WatchKit

/// Hält das laufende Match und speichert es nach jeder Änderung,
/// damit es nach dem Schließen der App weiterläuft.
@MainActor
final class MatchStore: ObservableObject {
    @Published private(set) var match: Match {
        didSet { save() }
    }

    private static let storageKey = "currentMatch.v1"
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let data = defaults.data(forKey: Self.storageKey),
           let saved = try? JSONDecoder().decode(Match.self, from: data) {
            match = saved
        } else {
            match = Match(settings: MatchPreset.tennisBestOf3.settings)
        }
    }

    var state: ScoreState { match.state }

    func score(_ player: Player) {
        guard !match.state.isFinished else { return }
        match.score(player)
        let device = WKInterfaceDevice.current()
        if match.state.isFinished {
            device.play(.success)
        } else if match.state.changeEnds {
            device.play(.notification)
        } else {
            device.play(.click)
        }
    }

    func undo() {
        guard match.canUndo else { return }
        match.undo()
        WKInterfaceDevice.current().play(.directionDown)
    }

    func restart() {
        match = match.restarted()
    }

    func startNewMatch(with settings: MatchSettings) {
        match = Match(settings: settings)
    }

    func toggleFirstServer() {
        match = match.withFirstServer(match.settings.firstServer.other)
    }

    private func save() {
        if let data = try? JSONEncoder().encode(match) {
            defaults.set(data, forKey: Self.storageKey)
        }
    }
}
