# Tennis-Zähler für die Apple Watch

Native watchOS-App (SwiftUI, ab watchOS 10). Läuft allein auf der Uhr, ohne iPhone-App.

## Was du brauchst

- Einen Mac mit **Xcode 15 oder neuer** (kostenlos im App Store)
- Dein iPhone, mit dem die Apple Watch gekoppelt ist
- Eine Apple-ID. Die kostenlose reicht; dann läuft die App **7 Tage** und du installierst sie danach neu. Mit dem bezahlten Developer-Programm (99 €/Jahr) hält sie ein Jahr.

## Ordner

```
Sources/Shared/Scoring.swift     Zähl-Logik (ohne Oberfläche)
Sources/WatchApp/*.swift         Oberfläche für die Uhr
Tests/ScoringCoreTests/          Tests der Zähl-Logik
Package.swift                    nur für `swift test`
project.yml                      Projektbeschreibung für XcodeGen
.github/workflows/testflight.yml Cloud-Build für TestFlight
```

## 1. Xcode-Projekt anlegen

**Weg A, von Hand (ohne Zusatz-Tools):**

1. Xcode öffnen → *File → New → Project…* → oben **watchOS** → **App** → *Next*.
2. Product Name: `TennisScore`, Interface: SwiftUI, Language: Swift.
   Bei der Auswahl **"Watch-only App"** nehmen. *Next*, Speicherort wählen.
3. Im Projekt links die von Xcode erzeugten Dateien löschen: `ContentView.swift`, `TennisScoreApp.swift` und `Assets.xcassets` (→ *Move to Trash*). Das Icon ist in `Sources/WatchApp/Assets.xcassets` schon enthalten.
4. Die Ordner `Sources/Shared` und `Sources/WatchApp` aus diesem Paket in die linke Spalte ziehen, auf den Ordner `TennisScore Watch App`.
   Im Dialog: *Copy items if needed* an, Target **TennisScore Watch App** angehakt.

**Weg B, automatisch mit XcodeGen:**

```
brew install xcodegen
cd <dieser Ordner>
xcodegen generate
open TennisScore.xcodeproj
```

Zum Ausprobieren das Schema **TennisScore Watch App** wählen.

**Weg C, ohne Mac:** siehe `EINRICHTUNG-TESTFLIGHT.md` (Cloud-Build und TestFlight).

## 2. Signieren

1. *Xcode → Settings → Accounts* → `+` → deine Apple-ID hinzufügen.
2. Links das Projekt anklicken → Target wählen → Reiter **Signing & Capabilities**.
3. *Automatically manage signing* an, bei **Team** dein "(Personal Team)" wählen.
4. Falls Xcode meckert, dass die Bundle-ID vergeben ist: bei *Bundle Identifier* etwas Eigenes eintragen, z. B. `de.deinname.tennisscore.watchkitapp`.

## 3. Uhr vorbereiten (einmalig)

1. iPhone per Kabel an den Mac, entsperren, "Diesem Computer vertrauen".
2. **Entwicklermodus** einschalten, auf dem iPhone und auf der Uhr:
   *Einstellungen → Datenschutz & Sicherheit → Entwicklermodus* → an, Neustart bestätigen.
   (Auf der Uhr erscheint der Punkt oft erst, nachdem Xcode die Uhr einmal gesehen hat.)
3. In Xcode *Window → Devices and Simulators* öffnen und warten, bis die Uhr erscheint und "bereit" ist. Das kann beim ersten Mal 5–15 Minuten dauern. Uhr und iPhone im selben WLAN lassen, Uhr entsperrt.

## 4. Auf die Uhr bringen

1. Oben in der Xcode-Leiste als Ziel deine **Apple Watch** wählen.
2. **▶ (Cmd+R)** drücken.
3. Beim ersten Mal auf dem iPhone ggf. *Einstellungen → Allgemein → VPN und Geräteverwaltung* → deinen Entwickler-Eintrag → *Vertrauen*.

Nach 7 Tagen (kostenlose Apple-ID) startet die App nicht mehr: einfach Schritt 4 wiederholen. Der gespeicherte Spielstand bleibt dabei meist erhalten.

## Tipp: App bleibt im Vordergrund

Standardmäßig springt die Uhr nach ca. 2 Minuten zurück zum Zifferblatt. Auf der Uhr:
*Einstellungen → Allgemein → Zurück zur Uhr* → **Tennis** → "Nach 1 Stunde".

## Tests der Zähl-Logik

Im Terminal in diesem Ordner:

```
swift test
```

## Bedienung

- **Obere Hälfte antippen:** Punkt für dich. **Untere Hälfte:** Punkt für den Gegner.
- **↶ oben links:** letzten Punkt zurücknehmen, beliebig oft.
- **Gelber Punkt:** wer gerade aufschlägt. Vor dem ersten Punkt kannst du in der Mitte "Aufschlag tauschen" antippen.
- **"↔ Seitenwechsel"** erscheint (mit Vibration), wenn die Seiten gewechselt werden: nach jedem ungeraden Game und im Tiebreak alle 6 Punkte.
- **Zahnrad oben rechts:** Einstellungen und neues Match.
- Das laufende Match wird nach jedem Punkt gespeichert.

## Einstellungen

| Einstellung | Möglichkeiten |
|---|---|
| Vorlagen | Tennis Best of 3, Tennis Best of 5 (Entscheidungssatz mit Tiebreak bis 10), Padel (Golden Point) |
| Sätze | Best of 1, 3 oder 5 |
| Games pro Satz | 2 bis 10 |
| Golden Point | bei 40:40 entscheidet der nächste Punkt, statt Einstand/AD |
| Tiebreak | an/aus, bis 5 bis 15 Punkte (mit 2 Punkten Vorsprung) |
| Entscheidungssatz | wie andere Sätze · Tiebreak bis 10 (Wimbledon) · ohne Tiebreak · Match-Tiebreak bis 10 |
| Aufschlag | wer beginnt |

Geänderte Einstellungen gelten ab dem nächsten Match.
