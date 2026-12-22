# Tennis-App ohne Mac und kostenlos: Cloud-IPA + Sideloadly

> **Experimentell:** Sideloadly ist für iPhone-Apps gemacht. Damit die Watch-App mitkommt,
> baut dieser Weg eine kleine iPhone-App, in der die Watch-App steckt. iOS soll sie dann auf die Uhr spielen.
> Das klappt oft, aber nicht garantiert. Sicher funktionieren nur Xcode auf einem Mac und TestFlight.

Ablauf: GitHub baut auf einem Cloud-Mac eine unsignierte `TennisScore.ipa`. Du lädst sie herunter.
Sideloadly signiert sie auf Windows mit deiner kostenlosen Apple-ID und installiert sie per Kabel aufs iPhone.
Von dort kommt die App auf die Uhr.

**Kosten:** 0 €. **Haltbarkeit:** 7 Tage, danach wiederholst du Schritt 5 (dauert eine Minute).

---

## Schritt 1: Code zu GitHub

1. Erstelle ein kostenloses Konto auf github.com, falls du noch keins hast.
2. Klicke auf **New repository** → Name `tennisscore` → **Public** (dann sind die Cloud-Macs unbegrenzt gratis) → *Create repository*.
   Bei *Private* reicht das Freikontingent für einige Builds im Monat.
3. Klicke auf *uploading an existing file* und ziehe den **Inhalt** des Ordners `TennisScore` hinein
   (`.github`, `Sources`, `Tests`, `Package.swift`, `project.yml`, `project-sideload.yml`, …) → *Commit changes*.
4. Prüfe, dass es die Datei `.github/workflows/build-ipa.yml` gibt.
   Falls der Ordner `.github` fehlt: *Add file → Create new file* → als Namen `.github/workflows/build-ipa.yml` eintippen → den Inhalt der Datei hineinkopieren → *Commit changes*.

## Schritt 2: IPA bauen lassen

1. Öffne im Repository den Reiter **Actions**. Falls nötig, klicke auf *I understand my workflows, go ahead and enable them*.
2. Wähle links **IPA bauen** → **Run workflow** → *Run workflow*.
3. Warte etwa 10–15 Minuten.
   - **Grüner Haken:** Klicke auf den Lauf. Ganz unten unter **Artifacts** lädst du **TennisScore-IPA** herunter (eine ZIP-Datei).
     Entpacke sie, darin liegt `TennisScore.ipa`.
   - **Rotes X:** Klicke den roten Schritt an, kopiere die Meldungen und schick sie mir.

## Schritt 3: Sideloadly und Apple-Treiber installieren

1. Installiere **iTunes von apple.com** (nicht die Microsoft-Store-Version!) und **iCloud von apple.com**.
   Sideloadly braucht deren Treiber, die Seite von Sideloadly verlinkt sie.
   Falls die Store-Version schon installiert ist, deinstalliere sie vorher.
2. Lade **Sideloadly** von der offiziellen Seite **sideloadly.io** herunter und installiere es.
   Lade es nicht von anderen Seiten herunter.

## Schritt 4: iPhone vorbereiten

- Schließe das iPhone per USB-Kabel an, entsperre es und tippe auf **„Vertrauen“**.
- **Entwicklermodus** ist schon an (Einstellungen → Datenschutz & Sicherheit).
- Die Uhr ist gekoppelt, in der Nähe und entsperrt.
- In der iPhone-App **Watch** → *Allgemein* → **Automatische App-Installation** einschalten.

## Schritt 5: Installieren

1. Starte Sideloadly. Oben links sollte dein iPhone „Bokica“ stehen.
2. Ziehe `TennisScore.ipa` in das Fenster.
3. Bei **Apple ID** trägst du deine Apple-ID ein.
4. Klicke auf **Advanced options**:
   - **„Remove watch app“ darf NICHT angehakt sein**, sonst fehlt genau die Uhr-App.
   - Alles andere lässt du, wie es ist.
5. Klicke auf **Start**. Das Passwort und gegebenenfalls den Bestätigungscode gibst du selbst in das Fenster von Sideloadly ein.
   Sideloadly meldet sich damit bei Apple an, um ein 7-Tage-Zertifikat zu erzeugen.
   Wenn du deine Haupt-Apple-ID dafür nicht nehmen willst, kannst du eine zweite, kostenlose Apple-ID anlegen und die verwenden.
6. Wenn unten **„Done.“** steht, öffne auf dem iPhone *Einstellungen → Allgemein → VPN und Geräteverwaltung* → deine Apple-ID → **Vertrauen**.

## Schritt 6: Auf die Uhr

- Auf dem iPhone ist jetzt die App „Tennis“ (zeigt nur einen Hinweis).
- Die Uhr-App sollte nach 1–5 Minuten von selbst auf der Uhr erscheinen.
- Falls nicht: iPhone-App **Watch** → *Meine Uhr* → nach unten scrollen bis *Auf der Apple Watch verfügbar* → bei **Tennis** auf **Installieren** tippen.

**Taucht „Tennis“ dort gar nicht auf, oder bricht die Installation ab?** Dann hat das Sideloading die Watch-App nicht übernommen.
Mach einen Screenshot, schick ihn mir, und wir probieren die nächste Variante. Notfalls bleibt der Mac.

---

## Gut zu wissen

- **Nach 7 Tagen** startet die App nicht mehr. Dann wiederholst du Schritt 5 mit derselben IPA, und dein Spielstand bleibt erhalten.
- **Grenzen der kostenlosen Apple-ID:** höchstens 3 selbst installierte Apps gleichzeitig und 10 App-IDs pro Woche.
  Die Tennis-App braucht 2 davon (iPhone und Uhr).
- **Neue Version:** Wenn ich am Code etwas ändere, lädst du die geänderten Dateien zu GitHub hoch und machst ab Schritt 2 weiter.
- **Fehler „No runner matching macos-26“:** In `.github/workflows/build-ipa.yml` ersetzt du `macos-26` durch `macos-latest`.
