# The Perfect App – iPhone-App mit Widget installieren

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
