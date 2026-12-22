// Zähl-Logik für Tennis und Padel.
// Keine Abhängigkeit zu SwiftUI oder WatchKit, damit sie mit `swift test` geprüft werden kann.

public enum Player: Int, Codable, CaseIterable, Sendable {
    case me = 0
    case opponent = 1

    public var other: Player { self == .me ? .opponent : .me }

    public var name: String { self == .me ? "Ich" : "Gegner" }
}

/// Wie der Entscheidungssatz gespielt wird (z. B. der 3. Satz bei Best of 3).
public enum DecidingSetMode: String, Codable, CaseIterable, Identifiable, Sendable {
    /// Wie die anderen Sätze.
    case normal
    /// Tiebreak bis 10 beim Gleichstand (Wimbledon-Regel).
    case tiebreak10
    /// Kein Tiebreak, es wird mit zwei Games Vorsprung ausgespielt.
    case noTiebreak
    /// Der ganze Satz ist ein Match-Tiebreak bis 10.
    case matchTiebreak

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .normal: return "Wie andere Sätze"
        case .tiebreak10: return "Tiebreak bis 10"
        case .noTiebreak: return "Ohne Tiebreak"
        case .matchTiebreak: return "Match-Tiebreak"
        }
    }
}

public struct MatchSettings: Codable, Equatable, Sendable {
    public var bestOf: Int
    public var gamesPerSet: Int
    public var goldenPoint: Bool
    public var tiebreakEnabled: Bool
    public var tiebreakPoints: Int
    public var decidingSet: DecidingSetMode
    public var firstServer: Player

    public static let bestOfOptions = [1, 3, 5]
    public static let gamesRange = 2...10
    public static let tiebreakRange = 5...15
    public static let longTiebreakPoints = 10

    public init(
        bestOf: Int = 3,
        gamesPerSet: Int = 6,
        goldenPoint: Bool = false,
        tiebreakEnabled: Bool = true,
        tiebreakPoints: Int = 7,
        decidingSet: DecidingSetMode = .normal,
        firstServer: Player = .me
    ) {
        self.bestOf = bestOf
        self.gamesPerSet = gamesPerSet
        self.goldenPoint = goldenPoint
        self.tiebreakEnabled = tiebreakEnabled
        self.tiebreakPoints = tiebreakPoints
        self.decidingSet = decidingSet
        self.firstServer = firstServer
    }

    public var setsToWin: Int { bestOf / 2 + 1 }

    /// Bringt ungültige Werte (z. B. aus alten Speicherständen) in den erlaubten Bereich.
    public func normalized() -> MatchSettings {
        var s = self
        if !Self.bestOfOptions.contains(s.bestOf) { s.bestOf = 3 }
        s.gamesPerSet = min(max(s.gamesPerSet, Self.gamesRange.lowerBound), Self.gamesRange.upperBound)
        s.tiebreakPoints = min(max(s.tiebreakPoints, Self.tiebreakRange.lowerBound), Self.tiebreakRange.upperBound)
        return s
    }
}

public struct MatchPreset: Identifiable, Sendable {
    public let name: String
    public let settings: MatchSettings
    public var id: String { name }

    public static let tennisBestOf3 = MatchPreset(
        name: "Tennis Best of 3",
        settings: MatchSettings(bestOf: 3, gamesPerSet: 6, goldenPoint: false,
                                tiebreakEnabled: true, tiebreakPoints: 7, decidingSet: .normal)
    )
    public static let tennisBestOf5 = MatchPreset(
        name: "Tennis Best of 5",
        settings: MatchSettings(bestOf: 5, gamesPerSet: 6, goldenPoint: false,
                                tiebreakEnabled: true, tiebreakPoints: 7, decidingSet: .tiebreak10)
    )
    public static let padel = MatchPreset(
        name: "Padel",
        settings: MatchSettings(bestOf: 3, gamesPerSet: 6, goldenPoint: true,
                                tiebreakEnabled: true, tiebreakPoints: 7, decidingSet: .normal)
    )

    public static let all: [MatchPreset] = [tennisBestOf3, tennisBestOf5, padel]
}

public struct SetScore: Codable, Equatable, Sendable {
    /// Games pro Spieler, Index = Player.rawValue. Beim Match-Tiebreak 1:0.
    public let games: [Int]
    /// Punkte im Tiebreak, falls einer gespielt wurde.
    public let tiebreak: [Int]?
    public let isMatchTiebreak: Bool

    public var winner: Player {
        let values = isMatchTiebreak ? (tiebreak ?? games) : games
        return values[0] > values[1] ? .me : .opponent
    }

    public func displayText(for player: Player) -> String {
        if isMatchTiebreak, let tb = tiebreak { return "\(tb[player.rawValue])" }
        return "\(games[player.rawValue])"
    }
}

/// Der aktuelle Spielstand. Wird nur über `score(_:)` verändert.
public struct ScoreState: Equatable, Sendable {
    public let settings: MatchSettings
    public private(set) var completedSets: [SetScore] = []
    public private(set) var setsWon = [0, 0]
    public private(set) var games = [0, 0]
    /// Punkte im laufenden Game oder Tiebreak.
    public private(set) var points = [0, 0]
    /// Gesetzt, solange ein Tiebreak läuft: die Punktzahl, bis zu der gespielt wird.
    public private(set) var tiebreakTarget: Int?
    public private(set) var isMatchTiebreak = false
    /// Aufschläger des laufenden Games; im Tiebreak der, der den ersten Punkt aufschlägt.
    public private(set) var gameServer: Player
    public private(set) var winner: Player?
    /// True direkt nach dem Punkt, nach dem die Seiten gewechselt werden.
    public private(set) var changeEnds = false
    /// Gespielte Games im ganzen Match; ein Tiebreak zählt als ein Game.
    public private(set) var totalGames = 0

    public init(settings: MatchSettings) {
        self.settings = settings
        self.gameServer = settings.firstServer
        startSet()
    }

    public var inTiebreak: Bool { tiebreakTarget != nil }
    public var isFinished: Bool { winner != nil }
    public var currentSetNumber: Int { completedSets.count + 1 }

    public var isDecidingSet: Bool {
        let needed = settings.setsToWin - 1
        return setsWon[0] == needed && setsWon[1] == needed
    }

    /// Wer den nächsten Punkt aufschlägt.
    public var server: Player {
        guard inTiebreak else { return gameServer }
        let played = points[0] + points[1]
        if played == 0 { return gameServer }
        // Danach wechselt der Aufschlag alle zwei Punkte.
        return ((played - 1) / 2) % 2 == 0 ? gameServer.other : gameServer
    }

    // MARK: Punkte zählen

    public mutating func score(_ player: Player) {
        guard winner == nil else { return }
        changeEnds = false
        let w = player.rawValue, l = player.other.rawValue
        points[w] += 1

        if let target = tiebreakTarget {
            if points[w] >= target && points[w] - points[l] >= 2 {
                finishTiebreak(winner: player)
            } else if (points[0] + points[1]) % 6 == 0 {
                changeEnds = true
            }
        } else if points[w] >= 4 && (points[w] - points[l] >= 2 || settings.goldenPoint) {
            finishGame(winner: player)
        }
    }

    private var tiebreakTargetForCurrentSet: Int? {
        if isDecidingSet {
            switch settings.decidingSet {
            case .normal: break
            case .tiebreak10: return MatchSettings.longTiebreakPoints
            case .noTiebreak, .matchTiebreak: return nil
            }
        }
        return settings.tiebreakEnabled ? settings.tiebreakPoints : nil
    }

    private mutating func startSet() {
        games = [0, 0]
        points = [0, 0]
        tiebreakTarget = nil
        isMatchTiebreak = false
        if isDecidingSet && settings.decidingSet == .matchTiebreak {
            tiebreakTarget = MatchSettings.longTiebreakPoints
            isMatchTiebreak = true
        }
    }

    private mutating func endGame() {
        points = [0, 0]
        gameServer = gameServer.other
        totalGames += 1
    }

    private mutating func finishGame(winner player: Player) {
        let w = player.rawValue, l = player.other.rawValue
        games[w] += 1
        endGame()
        let n = settings.gamesPerSet
        if games[w] >= n && games[w] - games[l] >= 2 {
            finishSet(winner: player, tiebreak: nil)
        } else if games[0] == n && games[1] == n, let target = tiebreakTargetForCurrentSet {
            tiebreakTarget = target
        }
        updateChangeEnds()
    }

    private mutating func finishTiebreak(winner player: Player) {
        let tiebreakPoints = points
        if isMatchTiebreak {
            games = player == .me ? [1, 0] : [0, 1]
        } else {
            games[player.rawValue] += 1
        }
        endGame()
        finishSet(winner: player, tiebreak: tiebreakPoints)
        updateChangeEnds()
    }

    private mutating func finishSet(winner player: Player, tiebreak: [Int]?) {
        completedSets.append(SetScore(games: games, tiebreak: tiebreak, isMatchTiebreak: isMatchTiebreak))
        setsWon[player.rawValue] += 1
        if setsWon[player.rawValue] >= settings.setsToWin {
            winner = player
            games = [0, 0]
            tiebreakTarget = nil
            isMatchTiebreak = false
        } else {
            startSet()
        }
    }

    /// Seitenwechsel nach jedem ungeraden Game, über Satzgrenzen hinweg gezählt.
    private mutating func updateChangeEnds() {
        changeEnds = winner == nil && totalGames % 2 == 1
    }

    // MARK: Anzeige

    public func pointText(for player: Player) -> String {
        if winner != nil { return "" }
        let a = points[player.rawValue], b = points[player.other.rawValue]
        if inTiebreak { return "\(a)" }
        if a >= 3 && b >= 3 { return a > b ? "AD" : "40" }
        return ["0", "15", "30", "40"][min(a, 3)]
    }

    public var statusText: String? {
        if let winner { return winner == .me ? "Gewonnen" : "Verloren" }
        if isMatchTiebreak { return "Match-Tiebreak" }
        if inTiebreak { return "Tiebreak" }
        let a = points[0], b = points[1]
        if a >= 3 && b >= 3 {
            if a == b { return settings.goldenPoint ? "Golden Point" : "Einstand" }
            return a > b ? "Vorteil Ich" : "Vorteil Gegner"
        }
        return nil
    }
}

/// Ein Match: Einstellungen plus die Liste aller Punkte.
/// Rückgängig entfernt den letzten Punkt und rechnet den Stand neu aus.
public struct Match: Equatable, Sendable {
    public let settings: MatchSettings
    public private(set) var points: [Player]
    public private(set) var state: ScoreState

    public init(settings: MatchSettings, points: [Player] = []) {
        let normalized = settings.normalized()
        self.settings = normalized
        self.points = []
        self.state = ScoreState(settings: normalized)
        for p in points { score(p) }
    }

    public var canUndo: Bool { !points.isEmpty }
    public var hasStarted: Bool { !points.isEmpty }

    public mutating func score(_ player: Player) {
        guard !state.isFinished else { return }
        points.append(player)
        state.score(player)
    }

    public mutating func undo() {
        guard !points.isEmpty else { return }
        points.removeLast()
        var fresh = ScoreState(settings: settings)
        for p in points { fresh.score(p) }
        state = fresh
    }

    /// Ein neues Match mit denselben Einstellungen.
    public func restarted() -> Match { Match(settings: settings) }

    /// Wechselt den ersten Aufschläger, solange noch kein Punkt gespielt ist.
    public func withFirstServer(_ player: Player) -> Match {
        guard points.isEmpty else { return self }
        var s = settings
        s.firstServer = player
        return Match(settings: s)
    }
}

extension Match: Codable {
    private enum CodingKeys: String, CodingKey { case settings, points }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let settings = try c.decode(MatchSettings.self, forKey: .settings)
        let points = try c.decode([Player].self, forKey: .points)
        self.init(settings: settings, points: points)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(settings, forKey: .settings)
        try c.encode(points, forKey: .points)
    }
}
