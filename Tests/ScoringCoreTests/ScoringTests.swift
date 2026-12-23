import XCTest
import Foundation
@testable import ScoringCore

final class ScoringTests: XCTestCase {

    // MARK: Hilfen

    private func winPoints(_ m: inout Match, _ p: Player, _ n: Int) {
        for _ in 0..<n { m.score(p) }
    }

    /// Gewinnt ein Game zu null (nicht im Tiebreak).
    private func winGame(_ m: inout Match, _ p: Player) {
        XCTAssertFalse(m.state.inTiebreak)
        winPoints(&m, p, 4)
    }

    /// Spielt abwechselnd Games bis n:n.
    private func reachGamesAll(_ m: inout Match, _ n: Int) {
        for _ in 0..<n {
            winGame(&m, .me)
            winGame(&m, .opponent)
        }
    }

    private func winSet(_ m: inout Match, _ p: Player) {
        for _ in 0..<m.settings.gamesPerSet { winGame(&m, p) }
    }

    // MARK: Games

    func testPointsInGame() {
        var m = Match(settings: MatchSettings())
        XCTAssertEqual(m.state.pointText(for: .me), "0")
        m.score(.me)
        XCTAssertEqual(m.state.pointText(for: .me), "15")
        m.score(.me)
        XCTAssertEqual(m.state.pointText(for: .me), "30")
        m.score(.opponent)
        XCTAssertEqual(m.state.pointText(for: .opponent), "15")
        m.score(.me)
        XCTAssertEqual(m.state.pointText(for: .me), "40")
        m.score(.me)
        XCTAssertEqual(m.state.games, [1, 0])
        XCTAssertEqual(m.state.points, [0, 0])
    }

    func testDeuceAndAdvantage() {
        var m = Match(settings: MatchSettings())
        winPoints(&m, .me, 3)
        winPoints(&m, .opponent, 3)
        XCTAssertEqual(m.state.statusText, "Einstand")
        XCTAssertEqual(m.state.pointText(for: .me), "40")
        XCTAssertEqual(m.state.pointText(for: .opponent), "40")
        m.score(.me)
        XCTAssertEqual(m.state.pointText(for: .me), "AD")
        XCTAssertEqual(m.state.pointText(for: .opponent), "40")
        XCTAssertEqual(m.state.statusText, "Vorteil Ich")
        m.score(.opponent)
        XCTAssertEqual(m.state.statusText, "Einstand")
        m.score(.opponent)
        XCTAssertEqual(m.state.statusText, "Vorteil Gegner")
        XCTAssertEqual(m.state.games, [0, 0])
        m.score(.opponent)
        XCTAssertEqual(m.state.games, [0, 1])
    }

    func testGoldenPoint() {
        var m = Match(settings: MatchSettings(goldenPoint: true))
        winPoints(&m, .me, 3)
        winPoints(&m, .opponent, 3)
        XCTAssertEqual(m.state.statusText, "Golden Point")
        m.score(.opponent)
        XCTAssertEqual(m.state.games, [0, 1])
    }

    // MARK: Sätze

    func testSetSixFour() {
        var m = Match(settings: MatchSettings())
        reachGamesAll(&m, 4)
        winGame(&m, .me)
        winGame(&m, .me)
        XCTAssertEqual(m.state.completedSets.count, 1)
        XCTAssertEqual(m.state.completedSets[0].games, [6, 4])
        XCTAssertNil(m.state.completedSets[0].tiebreak)
        XCTAssertEqual(m.state.setsWon, [1, 0])
        XCTAssertEqual(m.state.games, [0, 0])
    }

    func testSixFiveIsNotASet() {
        var m = Match(settings: MatchSettings())
        reachGamesAll(&m, 5)
        winGame(&m, .me)
        XCTAssertEqual(m.state.games, [6, 5])
        XCTAssertTrue(m.state.completedSets.isEmpty)
        winGame(&m, .me)
        XCTAssertEqual(m.state.completedSets[0].games, [7, 5])
    }

    func testTiebreakAtSixAll() {
        var m = Match(settings: MatchSettings())
        reachGamesAll(&m, 6)
        XCTAssertTrue(m.state.inTiebreak)
        XCTAssertEqual(m.state.tiebreakTarget, 7)
        XCTAssertEqual(m.state.statusText, "Tiebreak")
        winPoints(&m, .opponent, 5)
        XCTAssertEqual(m.state.pointText(for: .opponent), "5")
        winPoints(&m, .me, 7)
        XCTAssertEqual(m.state.completedSets[0].games, [7, 6])
        XCTAssertEqual(m.state.completedSets[0].tiebreak, [7, 5])
        XCTAssertFalse(m.state.inTiebreak)
    }

    func testTiebreakNeedsTwoPointLead() {
        var m = Match(settings: MatchSettings())
        reachGamesAll(&m, 6)
        winPoints(&m, .me, 6)
        winPoints(&m, .opponent, 6)
        m.score(.me)
        XCTAssertTrue(m.state.inTiebreak, "7:6 reicht nicht")
        m.score(.opponent)
        m.score(.opponent)
        XCTAssertTrue(m.state.inTiebreak, "7:8 reicht nicht")
        m.score(.opponent)
        XCTAssertEqual(m.state.completedSets[0].tiebreak, [7, 9])
        XCTAssertEqual(m.state.completedSets[0].games, [6, 7])
    }

    func testCustomTiebreakLength() {
        var m = Match(settings: MatchSettings(tiebreakPoints: 5))
        reachGamesAll(&m, 6)
        XCTAssertEqual(m.state.tiebreakTarget, 5)
        winPoints(&m, .me, 5)
        XCTAssertEqual(m.state.completedSets[0].tiebreak, [5, 0])
    }

    func testNoTiebreakPlaysAdvantageSet() {
        var m = Match(settings: MatchSettings(tiebreakEnabled: false))
        reachGamesAll(&m, 6)
        XCTAssertFalse(m.state.inTiebreak)
        winGame(&m, .me)
        winGame(&m, .opponent)
        winGame(&m, .me)
        XCTAssertTrue(m.state.completedSets.isEmpty)
        winGame(&m, .me)
        XCTAssertEqual(m.state.completedSets[0].games, [9, 7])
    }

    func testFewGamesPerSet() {
        var m = Match(settings: MatchSettings(gamesPerSet: 4))
        reachGamesAll(&m, 4)
        XCTAssertTrue(m.state.inTiebreak)
        var n = Match(settings: MatchSettings(gamesPerSet: 2))
        winGame(&n, .me)
        winGame(&n, .me)
        XCTAssertEqual(n.state.completedSets[0].games, [2, 0])
    }

    // MARK: Match und Entscheidungssatz

    func testBestOfOne() {
        var m = Match(settings: MatchSettings(bestOf: 1))
        winSet(&m, .opponent)
        XCTAssertEqual(m.state.winner, .opponent)
        XCTAssertEqual(m.state.statusText, "Verloren")
    }

    func testBestOfThree() {
        var m = Match(settings: MatchSettings(bestOf: 3))
        winSet(&m, .me)
        XCTAssertNil(m.state.winner)
        winSet(&m, .me)
        XCTAssertEqual(m.state.winner, .me)
        XCTAssertEqual(m.state.statusText, "Gewonnen")
    }

    func testBestOfFive() {
        var m = Match(settings: MatchSettings(bestOf: 5))
        winSet(&m, .me)
        winSet(&m, .opponent)
        winSet(&m, .me)
        winSet(&m, .opponent)
        XCTAssertTrue(m.state.isDecidingSet)
        XCTAssertNil(m.state.winner)
        winSet(&m, .me)
        XCTAssertEqual(m.state.winner, .me)
        XCTAssertEqual(m.state.setsWon, [3, 2])
    }

    func testDecidingSetNormalUsesNormalTiebreak() {
        var m = Match(settings: MatchSettings(decidingSet: .normal))
        winSet(&m, .me)
        winSet(&m, .opponent)
        reachGamesAll(&m, 6)
        XCTAssertEqual(m.state.tiebreakTarget, 7)
    }

    func testDecidingSetTiebreakTen() {
        var m = Match(settings: MatchSettings(decidingSet: .tiebreak10))
        reachGamesAll(&m, 6)
        XCTAssertEqual(m.state.tiebreakTarget, 7, "Erster Satz: normaler Tiebreak")
        winPoints(&m, .me, 7)
        winSet(&m, .opponent)
        reachGamesAll(&m, 6)
        XCTAssertEqual(m.state.tiebreakTarget, 10)
        winPoints(&m, .opponent, 9)
        XCTAssertNil(m.state.winner)
        m.score(.opponent)
        XCTAssertEqual(m.state.winner, .opponent)
        XCTAssertEqual(m.state.completedSets[2].tiebreak, [0, 10])
    }

    func testDecidingSetTiebreakTenEvenIfTiebreaksAreOff() {
        var m = Match(settings: MatchSettings(tiebreakEnabled: false, decidingSet: .tiebreak10))
        winSet(&m, .me)
        winSet(&m, .opponent)
        reachGamesAll(&m, 6)
        XCTAssertEqual(m.state.tiebreakTarget, 10)
    }

    func testDecidingSetWithoutTiebreak() {
        var m = Match(settings: MatchSettings(decidingSet: .noTiebreak))
        reachGamesAll(&m, 6)
        XCTAssertTrue(m.state.inTiebreak, "Erster Satz hat Tiebreak")
        winPoints(&m, .me, 7)
        winSet(&m, .opponent)
        reachGamesAll(&m, 6)
        XCTAssertFalse(m.state.inTiebreak)
        winGame(&m, .me)
        winGame(&m, .me)
        XCTAssertEqual(m.state.winner, .me)
        XCTAssertEqual(m.state.completedSets[2].games, [8, 6])
    }

    func testMatchTiebreak() {
        var m = Match(settings: MatchSettings(decidingSet: .matchTiebreak))
        winSet(&m, .me)
        XCTAssertFalse(m.state.inTiebreak)
        winSet(&m, .opponent)
        XCTAssertTrue(m.state.inTiebreak)
        XCTAssertTrue(m.state.isMatchTiebreak)
        XCTAssertEqual(m.state.tiebreakTarget, 10)
        XCTAssertEqual(m.state.statusText, "Match-Tiebreak")
        winPoints(&m, .me, 9)
        winPoints(&m, .opponent, 9)
        m.score(.me)
        XCTAssertNil(m.state.winner)
        m.score(.me)
        XCTAssertEqual(m.state.winner, .me)
        let last = m.state.completedSets[2]
        XCTAssertTrue(last.isMatchTiebreak)
        XCTAssertEqual(last.games, [1, 0])
        XCTAssertEqual(last.tiebreak, [11, 9])
        XCTAssertEqual(last.displayText(for: .me), "11")
        XCTAssertEqual(last.winner, .me)
    }

    func testNoPointsAfterMatchEnd() {
        var m = Match(settings: MatchSettings(bestOf: 1))
        winSet(&m, .me)
        let before = m
        m.score(.opponent)
        XCTAssertEqual(m, before)
    }

    // MARK: Aufschlag

    func testServeAlternatesEachGame() {
        var m = Match(settings: MatchSettings(firstServer: .opponent))
        XCTAssertEqual(m.state.server, .opponent)
        winGame(&m, .me)
        XCTAssertEqual(m.state.server, .me)
        winGame(&m, .me)
        XCTAssertEqual(m.state.server, .opponent)
    }

    func testServeAcrossSets() {
        var m = Match(settings: MatchSettings(firstServer: .me))
        winSet(&m, .me) // 6 Games -> wieder .me
        XCTAssertEqual(m.state.server, .me)
        var n = Match(settings: MatchSettings(firstServer: .me))
        reachGamesAll(&n, 4)
        winGame(&n, .me)
        winGame(&n, .me) // 6:4, 10 Games
        XCTAssertEqual(n.state.server, .me)
        winGame(&n, .me)
        XCTAssertEqual(n.state.server, .opponent)
    }

    func testServeInTiebreak() {
        var m = Match(settings: MatchSettings(firstServer: .me))
        reachGamesAll(&m, 6) // 12 Games -> .me schlägt im Tiebreak zuerst auf
        let a = Player.me, b = Player.opponent
        let expected: [Player] = [a, b, b, a, a, b, b, a, a, b]
        var actual: [Player] = []
        for i in 0..<expected.count {
            actual.append(m.state.server)
            m.score(i % 2 == 0 ? .me : .opponent) // Gleichstand halten
        }
        XCTAssertEqual(actual, expected)
        // Tiebreak beenden: danach schlägt der andere auf.
        winPoints(&m, .me, 2)
        XCTAssertEqual(m.state.completedSets.count, 1)
        XCTAssertEqual(m.state.server, .opponent)
    }

    func testChangingFirstServerOnlyBeforeFirstPoint() {
        let m = Match(settings: MatchSettings(firstServer: .me))
        let swapped = m.withFirstServer(.opponent)
        XCTAssertEqual(swapped.state.server, .opponent)
        var started = m
        started.score(.me)
        XCTAssertEqual(started.withFirstServer(.opponent), started)
    }

    // MARK: Seitenwechsel

    func testChangeEndsAfterOddGames() {
        var m = Match(settings: MatchSettings())
        XCTAssertFalse(m.state.changeEnds)
        winGame(&m, .me)
        XCTAssertTrue(m.state.changeEnds, "nach Game 1")
        m.score(.me)
        XCTAssertFalse(m.state.changeEnds, "verschwindet nach dem nächsten Punkt")
        winPoints(&m, .me, 3)
        XCTAssertFalse(m.state.changeEnds, "nach Game 2 nicht")
        winGame(&m, .me)
        XCTAssertTrue(m.state.changeEnds, "nach Game 3")
    }

    func testChangeEndsAcrossSets() {
        // 6:3 = 9 Games -> Wechsel am Satzende
        var m = Match(settings: MatchSettings())
        reachGamesAll(&m, 3)
        winGame(&m, .me); winGame(&m, .me)
        XCTAssertFalse(m.state.changeEnds)
        winGame(&m, .me)
        XCTAssertEqual(m.state.completedSets.count, 1)
        XCTAssertTrue(m.state.changeEnds)

        // 6:4 = 10 Games -> kein Wechsel, aber nach Game 1 des nächsten Satzes
        var n = Match(settings: MatchSettings())
        reachGamesAll(&n, 4)
        winGame(&n, .me); winGame(&n, .me)
        XCTAssertFalse(n.state.changeEnds)
        winGame(&n, .opponent)
        XCTAssertTrue(n.state.changeEnds)
    }

    func testChangeEndsInTiebreakEverySixPoints() {
        var m = Match(settings: MatchSettings())
        reachGamesAll(&m, 6)
        winPoints(&m, .me, 3)
        winPoints(&m, .opponent, 2)
        XCTAssertFalse(m.state.changeEnds)
        m.score(.opponent)
        XCTAssertTrue(m.state.changeEnds)
        m.score(.opponent)
        XCTAssertFalse(m.state.changeEnds)
    }

    func testNoChangeEndsWhenMatchIsOver() {
        var m = Match(settings: MatchSettings(bestOf: 1))
        reachGamesAll(&m, 2)
        winGame(&m, .me); winGame(&m, .me); winGame(&m, .me)
        winGame(&m, .me) // 6:2, 8 Games
        XCTAssertEqual(m.state.winner, .me)
        var n = Match(settings: MatchSettings(bestOf: 1))
        reachGamesAll(&n, 3)
        winGame(&n, .me); winGame(&n, .me); winGame(&n, .me) // 6:3, 9 Games
        XCTAssertEqual(n.state.winner, .me)
        XCTAssertFalse(n.state.changeEnds)
    }

    // MARK: Rückgängig

    func testUndoRestoresPreviousState() {
        var m = Match(settings: MatchSettings())
        var snapshots: [ScoreState] = [m.state]
        var rng = SplitMix64(seed: 7)
        for _ in 0..<200 {
            if m.state.isFinished { break }
            m.score(rng.next() % 2 == 0 ? .me : .opponent)
            snapshots.append(m.state)
        }
        while m.canUndo {
            m.undo()
            snapshots.removeLast()
            XCTAssertEqual(m.state, snapshots.last)
        }
        XCTAssertEqual(m.state, ScoreState(settings: MatchSettings()))
    }

    func testUndoOnEmptyMatchDoesNothing() {
        var m = Match(settings: MatchSettings())
        m.undo()
        XCTAssertEqual(m, Match(settings: MatchSettings()))
    }

    func testUndoAfterMatchEndReopensMatch() {
        var m = Match(settings: MatchSettings(bestOf: 1))
        winSet(&m, .me)
        XCTAssertTrue(m.state.isFinished)
        m.undo()
        XCTAssertFalse(m.state.isFinished)
        XCTAssertEqual(m.state.games, [5, 0])
        XCTAssertEqual(m.state.points, [3, 0])
    }

    // MARK: Speichern und Einstellungen

    func testCodableRoundTrip() throws {
        var m = Match(settings: MatchPreset.padel.settings)
        var rng = SplitMix64(seed: 99)
        for _ in 0..<80 { m.score(rng.next() % 2 == 0 ? .me : .opponent) }
        let data = try JSONEncoder().encode(m)
        let decoded = try JSONDecoder().decode(Match.self, from: data)
        XCTAssertEqual(decoded, m)
    }

    func testNormalizedClampsValues() {
        let s = MatchSettings(bestOf: 4, gamesPerSet: 30, tiebreakPoints: 1).normalized()
        XCTAssertEqual(s.bestOf, 3)
        XCTAssertEqual(s.gamesPerSet, 10)
        XCTAssertEqual(s.tiebreakPoints, 5)
    }

    func testPresets() {
        XCTAssertEqual(MatchPreset.all.map(\.name), ["Tennis Best of 3", "Tennis Best of 5", "Padel"])
        XCTAssertEqual(MatchPreset.tennisBestOf5.settings.bestOf, 5)
        XCTAssertEqual(MatchPreset.tennisBestOf5.settings.decidingSet, .tiebreak10)
        XCTAssertTrue(MatchPreset.padel.settings.goldenPoint)
        XCTAssertFalse(MatchPreset.tennisBestOf3.settings.goldenPoint)
    }

    // MARK: Zufällige Matches

    func testRandomMatchesFollowTheRules() {
        var rng = SplitMix64(seed: 2026)
        for _ in 0..<20_000 {
            let settings = MatchSettings(
                bestOf: MatchSettings.bestOfOptions[Int(rng.next() % 3)],
                gamesPerSet: Int(rng.next() % 9) + 2,
                goldenPoint: rng.next() % 2 == 0,
                tiebreakEnabled: rng.next() % 4 != 0,
                tiebreakPoints: Int(rng.next() % 11) + 5,
                decidingSet: DecidingSetMode.allCases[Int(rng.next() % 4)],
                firstServer: rng.next() % 2 == 0 ? .me : .opponent
            )
            // Leicht ungleiche Spieler, damit Sätze ohne Tiebreak nicht ewig dauern.
            let bias = rng.next() % 2 == 0 ? 55 : 45
            var m = Match(settings: settings)
            var count = 0
            while !m.state.isFinished && count < 100_000 {
                m.score(rng.next() % 100 < bias ? .me : .opponent)
                count += 1
            }
            check(m)
        }
    }

    private func check(_ m: Match, file: StaticString = #filePath, line: UInt = #line) {
        let s = m.state, set = m.settings
        guard let winner = s.winner else {
            return XCTFail("Match endet nicht: \(set)", file: file, line: line)
        }
        XCTAssertEqual(s.setsWon[winner.rawValue], set.setsToWin, file: file, line: line)
        XCTAssertLessThan(s.setsWon[winner.other.rawValue], set.setsToWin, file: file, line: line)
        XCTAssertEqual(s.completedSets.count, s.setsWon[0] + s.setsWon[1], file: file, line: line)
        XCTAssertEqual(s.completedSets.last?.winner, winner, file: file, line: line)

        let n = set.gamesPerSet
        var won = [0, 0]
        for (i, cs) in s.completedSets.enumerated() {
            let deciding = won[0] == set.setsToWin - 1 && won[1] == set.setsToWin - 1
            let w = cs.winner.rawValue, l = 1 - w
            if cs.isMatchTiebreak {
                XCTAssertTrue(deciding && set.decidingSet == .matchTiebreak, "Satz \(i)", file: file, line: line)
                let tb = cs.tiebreak ?? [0, 0]
                XCTAssertGreaterThanOrEqual(tb[w], 10, file: file, line: line)
                XCTAssertGreaterThanOrEqual(tb[w] - tb[l], 2, file: file, line: line)
            } else if let tb = cs.tiebreak {
                XCTAssertEqual(cs.games[w], n + 1, file: file, line: line)
                XCTAssertEqual(cs.games[l], n, file: file, line: line)
                let target = deciding && set.decidingSet == .tiebreak10 ? 10 : set.tiebreakPoints
                XCTAssertGreaterThanOrEqual(tb[w], target, file: file, line: line)
                XCTAssertGreaterThanOrEqual(tb[w] - tb[l], 2, file: file, line: line)
                XCTAssertTrue(tb[w] == target || tb[w] - tb[l] == 2, "Tiebreak zu lang", file: file, line: line)
            } else {
                XCTAssertGreaterThanOrEqual(cs.games[w], n, file: file, line: line)
                XCTAssertGreaterThanOrEqual(cs.games[w] - cs.games[l], 2, file: file, line: line)
                XCTAssertTrue(cs.games[w] == n || cs.games[w] - cs.games[l] == 2, "Satz zu lang", file: file, line: line)
                let hadTiebreak: Bool = {
                    if deciding {
                        switch set.decidingSet {
                        case .normal: return set.tiebreakEnabled
                        case .tiebreak10: return true
                        case .noTiebreak, .matchTiebreak: return false
                        }
                    }
                    return set.tiebreakEnabled
                }()
                if hadTiebreak {
                    XCTAssertLessThanOrEqual(cs.games[w], n + 1, "Tiebreak übersprungen", file: file, line: line)
                    XCTAssertLessThan(cs.games[l], n, file: file, line: line)
                }
            }
            won[w] += 1
        }

        // Neu einlesen ergibt denselben Stand.
        XCTAssertEqual(Match(settings: set, points: m.points), m, file: file, line: line)
    }
}

/// Kleiner, reproduzierbarer Zufallsgenerator.
struct SplitMix64: RandomNumberGenerator {
    private var state: UInt64
    init(seed: UInt64) { state = seed }
    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}
