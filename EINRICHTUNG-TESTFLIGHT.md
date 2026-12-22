# Tennis-App auf die Apple Watch – ohne Mac

Ein Mac in der Cloud (GitHub Actions) baut die App und lädt sie zu **TestFlight** hoch.
Von dort installierst du sie mit dem iPhone auf die Uhr. Alles Übrige erledigst du im Browser unter Windows.

**Einmalig:** ca. 45 Minuten, plus die Wartezeit auf die Freischaltung bei Apple.
**Danach:** Für jedes Update klickst du einmal auf „Run workflow“.

## Was im ZIP steckt

| Ordner | Wohin? |
|---|---|
| `TennisScore/` | kommt zu GitHub |
| `Signatur-Werkzeug/` | **bleibt auf deinem PC**, hier entstehen geheime Schlüssel |

Entpacke das ZIP an einen festen Ort, zum Beispiel `Dokumente\TennisScore-Setup`.

---

## Schritt 0: Konten

1. **Apple Developer Program** (99 €/Jahr). Am einfachsten installierst du auf dem iPhone die App **„Apple Developer“** und tippst dort auf *Account → Enroll Now*.
   Die Freischaltung dauert meist ein paar Stunden, manchmal bis zu 2 Tage. Erst danach geht es weiter.
2. Ein kostenloses **GitHub-Konto** auf github.com.

## Schritt 1: Zwei App-IDs anlegen

Öffne [developer.apple.com/account/resources/identifiers](https://developer.apple.com/account/resources/identifiers/list) und melde dich an.

Klicke auf **+** → *App IDs* → *Continue* → *App* → *Continue*:

| | Description | Bundle ID (Explicit) |
|---|---|---|
| 1. | `TennisScore` | `com.DEINNAME.tennisscore` |
| 2. | `TennisScore Watch` | `com.DEINNAME.tennisscore.watchkitapp` |

Ersetze `DEINNAME` durch etwas Eigenes, nur Kleinbuchstaben ohne Umlaute, zum Beispiel `com.bozidar.tennisscore`.
Die zweite ID muss **genau** die erste plus `.watchkitapp` sein. Unter *Capabilities* hakst du nichts an.

## Schritt 2: Zertifikatsanfrage erzeugen

Öffne im Ordner `Signatur-Werkzeug` PowerShell (Shift + Rechtsklick in den Ordner → *In Terminal öffnen*) und gib ein:

```powershell
powershell -ExecutionPolicy Bypass -File .\1-Zertifikatsanfrage-erstellen.ps1
```

Danach liegt dort `TennisScore.certSigningRequest`, und im Unterordner `privat\` liegt dein Schlüssel (geheim).

## Schritt 3: Zertifikat bei Apple holen

1. Öffne [Certificates](https://developer.apple.com/account/resources/certificates/list) → **+** → **Apple Distribution** → *Continue*.
2. Lade `TennisScore.certSigningRequest` hoch → *Continue* → **Download**.
3. Die heruntergeladene `distribution.cer` legst du in den Ordner `Signatur-Werkzeug`.

## Schritt 4: Zwei Profile anlegen

Öffne [Profiles](https://developer.apple.com/account/resources/profiles/list) → **+** → unter *Distribution* **App Store Connect** → *Continue*:

1. Wähle die App-ID `com.DEINNAME.tennisscore` → das Zertifikat aus Schritt 3 → Name: `TennisScore AppStore` → *Generate* → **Download**.
2. Dasselbe noch einmal mit `com.DEINNAME.tennisscore.watchkitapp`, Name: `TennisScore Watch AppStore`.

Beide `.mobileprovision`-Dateien legst du in den Ordner `Signatur-Werkzeug`.

## Schritt 5: App in App Store Connect anlegen

Öffne [appstoreconnect.apple.com](https://appstoreconnect.apple.com) → **Apps** → **+** → *Neue App*:

- Plattform: **iOS** (reine Watch-Apps laufen bei Apple unter iOS)
- Name: muss im ganzen App Store einmalig sein, zum Beispiel `Tennis Zähler Bozidar`. Er wird nirgends öffentlich gezeigt.
- Primäre Sprache: Deutsch
- Bundle-ID: `com.DEINNAME.tennisscore`
- SKU: `tennisscore`
- Benutzerzugriff: Vollständiger Zugriff

## Schritt 6: API-Schlüssel für den Upload

In App Store Connect öffnest du **Benutzer und Zugriff** → Reiter **Integrationen** → *App Store Connect API* → *Team-Schlüssel*.

1. Gegebenenfalls *Zugriff anfordern* bestätigen. Dann **+** (Schlüssel generieren): Name `GitHub`, Zugriff **App Manager**.
2. **Herunterladen**. Das geht nur ein einziges Mal! Die Datei `AuthKey_XXXXXXXXXX.p8` legst du in den Ordner `Signatur-Werkzeug`.
3. Über der Liste steht die **Issuer-ID** (sieht aus wie `12345678-aaaa-bbbb-cccc-1234567890ab`). Kopiere sie.

## Schritt 7: Secrets erzeugen

Im Ordner `Signatur-Werkzeug` liegen jetzt `distribution.cer`, zwei `.mobileprovision`-Dateien und `AuthKey_….p8`. In PowerShell gibst du ein:

```powershell
powershell -ExecutionPolicy Bypass -File .\2-Secrets-erstellen.ps1 -IssuerId DEINE-ISSUER-ID
```

Das Skript prüft, ob alles zusammenpasst. Danach stehen die 9 Werte in `privat\github-secrets.txt`.

## Schritt 8: Code zu GitHub

1. Auf github.com → **New repository** → Name `tennisscore` → **Private** → *Create repository*.
2. Klicke auf *uploading an existing file* und ziehe den **Inhalt** des Ordners `TennisScore` hinein
   (also `.github`, `Sources`, `Tests`, `Package.swift`, `project.yml`, …, nicht den Ordner selbst) → *Commit changes*.
3. Prüfe danach, dass im Repository die Datei `.github/workflows/testflight.yml` existiert.
   Falls der Ordner `.github` fehlt: *Add file → Create new file* → Name `.github/workflows/testflight.yml` → den Inhalt der Datei hineinkopieren → *Commit*.

## Schritt 9: Secrets eintragen

Im Repository öffnest du **Settings** → *Secrets and variables* → **Actions** → *New repository secret*. Das machst du für alle 9 Einträge aus `github-secrets.txt`:
Der **Name** ist der Text hinter `###`, der **Secret**-Wert ist die ganze Zeile darunter.

`APPLE_TEAM_ID`, `BUNDLE_ID`, `DIST_CERT_P12_BASE64`, `DIST_CERT_PASSWORD`, `PROFILE_APP_BASE64`, `PROFILE_WATCH_BASE64`, `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8_BASE64`

## Schritt 10: Bauen

Öffne den Reiter **Actions** → links **TestFlight** → **Run workflow** → *Run workflow*. Das dauert etwa 10–20 Minuten.

- **Grüner Haken:** hochgeladen. Apple braucht dann noch 5–30 Minuten zur Verarbeitung.
- **Rotes X:** Klicke den roten Schritt an, kopiere die Meldungen und schick sie mir.
  Der allererste Build ist auch der erste echte Test des Swift-Codes. Fehler sind dabei gut möglich und schnell behoben.

## Schritt 11: Auf die Uhr

1. In App Store Connect → deine App → **TestFlight** → *Interne Tests* **+** → Gruppe anlegen → dich selbst als Tester hinzufügen → den Build zur Gruppe hinzufügen.
2. Auf dem iPhone installierst du die App **TestFlight** aus dem App Store und meldest dich mit derselben Apple-ID an (oder öffnest die Einladungs-Mail).
3. In TestFlight erscheint „Tennis“. Mit *Installieren* landet die App auf der Uhr (Uhr in der Nähe, entsperrt, am Ladegerät geht es schneller).

Ein TestFlight-Build läuft **90 Tage**. Für ein Update startest du Schritt 10 neu, die Nummer zählt automatisch hoch.

---

## Gut zu wissen

- **Kosten bei GitHub:** Private Repositories haben ein Freikontingent an Build-Minuten, und Mac-Minuten zählen zehnfach. Ein Build braucht ca. 10–20 Minuten, das reicht für mehrere Builds im Monat. Ein **öffentliches** Repository ist unbegrenzt kostenlos; die Secrets bleiben auch dann geheim.
- **Fehler „No runner matching macos-26“:** In `.github/workflows/testflight.yml` ersetzt du `macos-26` durch `macos-latest`.
- **Sicherheit:** Den Ordner `Signatur-Werkzeug\privat` lädst du nie hoch. Nach Schritt 9 kannst du `github-secrets.txt` löschen. `schluessel.xml` und `zertifikat.p12` hebst du gut auf, falls du die Secrets neu eintragen musst.
- Das Zertifikat läuft nach einem Jahr ab. Dann wiederholst du die Schritte 2–4, 7 und 9.
