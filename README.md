# CodexFiles

Eine Ablage für Projektstände, Quellpakete, fertige Builds und zugehörige Hinweise.
Die Projekte liegen auf eigenen Branches. `intro` ist der Einstieg und enthält
nur diese Übersicht und die Regeln für Codex-Agenten.

## Strukturplan

| Branch | Inhalt und Pfade |
| --- | --- |
| [7zqt-linux](https://github.com/ds23238/CodexFiles/tree/7zqt-linux) | Qt-Port von 7-Zip unter `7zqt-linux/`, zugehöriger Workflow unter `.github/workflows/` |
| [lyricsfile](https://github.com/ds23238/CodexFiles/tree/lyricsfile) | Repository-Bundle und Bindings unter `handoff-6ca0dcf/`, Integrationsempfehlung unter `recommendations/` |
| [lyricsbridge](https://github.com/ds23238/CodexFiles/tree/lyricsbridge) | Repository-Bundle und Bindings unter `handoff-6ca0dcf/`; benötigt Lyricsfile |
| [verso](https://github.com/ds23238/CodexFiles/tree/verso) | Portable Linux-/Windows-Builds und Web-App unter `handoff-6ca0dcf/` |
| `intro` | `README.md` und `AGENTS.md` |

Projekt holen: `git clone --branch <Branch> --single-branch https://github.com/ds23238/CodexFiles.git`.
Bei einem vorhandenen Klon: `git fetch origin`, dann `git switch <Branch>`.
Die bisherigen Unterordner bleiben erhalten; jeder Projektbranch enthält nur
seine eigenen Dateien sowie passende Metadaten und Dokumentation.

## Herkunft und Sicherung

Ausgangsstand: `26e44927f83a652cece38a14a5444e6c1680c84f` (ehemals `main`). Die bisherige Git-Historie bleibt
als Vorgeschichte erhalten. `7zqt-plasma6` erhält keinen eigenen Branch und ist
in den aktuellen Dateibäumen nicht enthalten. Historische Dateien lassen sich
über den Ausgangscommit oder das vor der Aufteilung erzeugte Git-Bundle abrufen.
Das vollständige Backup liegt außerhalb des Repository-Ordners.
`main` wird nach erfolgreicher Prüfung der Projektbranches entfernt.

Die Bibliotheks-Bundles sind eigenständige Repositories mit eigener Historie;
die Verso-Dateien sind Build-Artefakte, kein vollständiger Verso-Quellcheckout.
