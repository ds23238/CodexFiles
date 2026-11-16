# TSA-Sync: Hybrid-Testbuild

Linux-AppImage des Branches `hybrid` von
[ds23238/Tuo-School-App](https://github.com/ds23238/Tuo-School-App),
Quellstand **c268155dc4dca98a9da9ad78dd9c4933cb2262a9**.

Dieser Projektbranch enthält ausschließlich den angeforderten Testbuild und
zugehörige Metadaten. Die anderen Branches in CodexFiles bleiben unverändert.

## Enthalten

- [AppImage für Linux x86_64 / amd64](hybrid-c268155/TSA-Sync_0.2.0_hybrid-c268155_amd64.AppImage)
- [SHA-256-Prüfsumme](hybrid-c268155/SHA256SUMS)
- [Build-Herkunft und Prüfungen](hybrid-c268155/MANIFEST.json)
- [Testbericht und Checkliste zum Quellstand](https://github.com/ds23238/Tuo-School-App/blob/c268155dc4dca98a9da9ad78dd9c4933cb2262a9/docs/hybrid-validation.md)

Der Build entstand lokal in einer Ubuntu-22.04-Containerumgebung, ohne Start eines
GitHub-Actions-Workflows. Die App-Version bleibt 0.2.0; der Dateiname unterscheidet
diesen Hybrid-Teststand vom regulären Release.

## Änderungen in diesem Stand

- Moodle-Nachrichten, Mail und Benachrichtigungen starten wieder nativ.
- WebUntis öffnet direkt das Mitteilungszentrum statt der Startseite.
- Native/Web-Anzeige ist je Bereich einstellbar und wird gespeichert. Standard:
  Web für Kurse und WebUntis, Native für Moodle-Mitteilungen.
- In Web-Ansichten lässt sich ein tatsächlich gespeichertes Passwort samt
  Benutzername auf Knopfdruck anzeigen. Tokens und App-Schlüssel werden nicht
  angezeigt. Die Anzeige verschwindet nach 30 Sekunden, Fokusverlust oder beim
  Verlassen der Ansicht.

## Starten

Die AppImage-Datei herunterladen und ausführbar machen:

```sh
chmod +x TSA-Sync_0.2.0_hybrid-c268155_amd64.AppImage
./TSA-Sync_0.2.0_hybrid-c268155_amd64.AppImage
```

Falls FUSE nicht verfügbar ist:

```sh
APPIMAGE_EXTRACT_AND_RUN=1 ./TSA-Sync_0.2.0_hybrid-c268155_amd64.AppImage
```

Die Datei ist für **Linux auf x86_64**, nicht für ARM oder Windows. Für die
Dateien in diesem privaten Repository ist eine entsprechende GitHub-Anmeldung
nötig. Über die Dateiseite kann die AppImage als Rohdatei heruntergeladen werden.

Vor dem Start andere TSA-Sync-Instanzen vollständig beenden, gegebenenfalls über
das Tray-Menü. Der Testbuild teilt die App-Kennung und den Datenordner mit einer
bestehenden TSA-Sync-Installation. Für einen vollständig getrennten Test bietet
sich ein separates Betriebssystem-Testkonto an.

## Prüfen

AppImage und `SHA256SUMS` in denselben Ordner herunterladen, dann:

```sh
sha256sum -c SHA256SUMS
```

Im Quellstand bestehen 93 Rust-Tests und fünf Playwright-Tests; zusätzlich sind
Svelte-/TypeScript-Prüfung, Frontend-Build und Clippy erfolgreich. Eine echte
WebUntis-Anmeldung und der Autologin bei wechselnden Proxy-Ausgangs-IPs sind damit
nicht abschließend geprüft. Details und spätere Praxistests stehen im verlinkten
Testbericht. Der Quell-PR bleibt bis zur Freigabe offen.

Die fertige AppImage wurde lokal gestartet; die Einstellungen zeigen die
vorgesehenen Standardwerte. Testbilder: [Start](hybrid-c268155/smoke-start.png),
[Einstellungen](hybrid-c268155/smoke-settings.png).
