# Regeln für Codex-Agenten

- Vor Änderungen `git status`, den aktiven Branch und die Projekt-README prüfen.
  Nutzeränderungen erhalten; keine fremden Änderungen zurücksetzen.
- `intro` ist der Standardbranch für Übersicht und Repository-Regeln. Hier nur
  `README.md` und `AGENTS.md` ablegen. Projektarbeit auf dem passenden Projektbranch
  ausführen; bei Bedarf Regeln mit `git show origin/intro:AGENTS.md` lesen.
- Projekte getrennt halten: `7zqt-linux`, `lyricsfile`, `lyricsbridge`, `verso`.
  Keine Projektdateien nach `intro` kopieren und keine vollständigen Projektbranches
  ineinander mergen. Gemeinsame Änderungen gezielt und nachvollziehbar übertragen.
- `7zqt-plasma6` nicht wieder in aktuelle Dateibäume aufnehmen. Bestehende
  Migrationstests und Legacy-Erkennung in `7zqt-linux` bleiben sinnvoll.
- Vor weiteren Strukturänderungen, History-Umschreibungen oder Branch-Löschungen
  ein vollständiges `git bundle create <Pfad-außerhalb-des-Repos> --all` erstellen,
  mit `git bundle verify` prüfen und den Sicherungspfad dokumentieren.
  Solche Eingriffe nur im ausdrücklich beauftragten Umfang durchführen.
- Vor Branch-Löschungen prüfen, dass benötigte Dateien und Metadaten in den
  Zielbranches enthalten und remote erreichbar sind. `intro` als Standard erhalten;
  `main` nicht ohne Auftrag neu anlegen.
- Binärartefakte und eingebettete Repository-Bundles nicht beiläufig verändern.
  Bei Änderungen SHA256SUMS, MANIFEST.json, Herkunft und README konsistent halten.
  Abhängigkeiten zwischen Lyricsbridge, Lyricsfile und Verso dokumentieren.
- Build-/Prüfskripte und vorhandene projektbezogene Anweisungen beachten.
  Geeignete Prüfungen ausführen; erfolgreiche Strukturprüfungen nicht als
  erfolgreiche Builds oder Laufzeitabnahme darstellen. Keine unbelegten Zusagen.
- Keine Zugangsdaten, temporären Builds oder Backups committen. Bestehende
  Projektpfade, Lizenzen und Herkunftsnachweise erhalten; Links bei Änderungen prüfen.
- Commits nur als `GPT 6.1 Sol <gpt_6_1_sol@localhost>` oder mit einer in der
  History belegten ds23238-Identität erstellen. Kleine, verständliche Commits;
  Änderungen und Prüfungen im Abschluss nennen.
