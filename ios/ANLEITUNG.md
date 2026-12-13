# The Perfect App – iPhone-App installieren

## Weg A: ohne Xcode (empfohlen, auch für ältere Macs und Windows)

GitHub baut die App automatisch. Du brauchst nur das Programm **Sideloadly**, dein iPhone und ein Kabel.

1. **App-Datei laden:** https://github.com/cas732/perfect-app-/releases/download/app/PerfectApp.ipa
2. **Sideloadly installieren:** https://sideloadly.io → Download für macOS (oder Windows).
3. **iPhone anschließen** und entsperren, „Diesem Computer vertrauen“ tippen.
4. **Sideloadly öffnen:** `PerfectApp.ipa` ins Fenster ziehen, oben deine Apple-ID eintragen, **Start** klicken. Passwort und ggf. den Bestätigungscode von Apple eingeben.
5. **Auf dem iPhone freischalten:**
   - Einstellungen → Datenschutz & Sicherheit → **Entwicklermodus** an (iPhone startet neu).
   - Einstellungen → Allgemein → **VPN & Geräteverwaltung** → deine Apple-ID → **Vertrauen**.
6. App öffnen. Widget: Home-Bildschirm lange drücken → Bearbeiten → Widget hinzufügen → „Perfect App“.

Alle 7 Tage läuft die Signatur ab: dann Schritt 4 wiederholen, deine Daten bleiben erhalten.
(In Sideloadly kannst du „Automatic refresh“ einschalten, dann passiert das im selben WLAN von allein.)

## Weg B: mit Xcode (braucht einen aktuellen Mac)

Du brauchst: einen Mac mit **Xcode** (kostenlos im Mac App Store), dein iPhone und ein USB-Kabel.

## 1. Code auf den Mac holen
1. Öffne https://github.com/cas732/perfect-app- am Mac.
2. Grüner Knopf **Code → Download ZIP**, dann die ZIP-Datei doppelklicken.
3. Im entpackten Ordner den Ordner **ios** öffnen.

## 2. Projekt erzeugen
1. **Rechtsklick auf `setup.command` → Öffnen → Öffnen** (nur beim ersten Mal nötig, danach reicht Doppelklick).
2. Ein Terminal-Fenster lädt kurz ein Hilfsprogramm und öffnet dann Xcode mit dem Projekt.

## 3. Mit deiner Apple-ID unterschreiben
1. Xcode → **Settings → Accounts → „+“ → Apple ID** und anmelden.
2. Links in Xcode ganz oben auf **PerfectApp** (blaues Symbol) klicken.
3. Unter **TARGETS** auf **PerfectApp** → Reiter **Signing & Capabilities** → bei **Team** dein Konto („Personal Team“) wählen.
4. Dasselbe für **PerfectWidget**.
5. Falls Xcode meckert, dass die Bundle-ID schon vergeben ist: bei beiden Targets `com.cas732` durch etwas Eigenes ersetzen (z. B. `com.caspar123`) und bei **App Groups** die Gruppe entsprechend anpassen. Beide Targets müssen dieselbe Gruppe haben.

## 4. Aufs iPhone spielen
1. iPhone per Kabel anschließen und entsperren, „Diesem Computer vertrauen“ tippen.
2. Auf dem iPhone: **Einstellungen → Datenschutz & Sicherheit → Entwicklermodus** einschalten (iPhone startet neu).
3. In Xcode oben in der Leiste dein iPhone als Ziel wählen und auf **▶︎** klicken.
4. Beim ersten Start: **Einstellungen → Allgemein → VPN & Geräteverwaltung → dein Apple-ID-Eintrag → Vertrauen**.

## 5. Widget hinzufügen
Home-Bildschirm lange drücken → **Bearbeiten → Widget hinzufügen** → „Perfect App“ suchen.
Es gibt klein (Gesamt-Level), mittel und groß (Hobbys mit Abhaken), plus zwei für den Sperrbildschirm.

## Gut zu wissen
- Mit einer kostenlosen Apple-ID läuft die App **7 Tage**. Danach einfach Schritt 4.3 wiederholen (Daten bleiben erhalten).
- Mit dem Apple-Entwicklerkonto (99 € im Jahr) läuft sie ein Jahr.
- Erinnerungen schaltest du im Person-Tab ein.
- Die Daten der Web-App (Safari) werden nicht übernommen, die App startet leer.
