# Builds zum Linux-Ausbau

Aus dem erweiterten Linux-Stand lokal gebaut, ohne GitHub Actions.
Buildbasis: Debian 13 / Qt 6.8.2. Architektur und Systemabhängigkeiten beachten;
die breite Zielsystemprüfung übernimmt der Nutzer.

| Architektur | Debian-Paket | Entpackbares Archiv | AppImage |
| --- | --- | --- | --- |
| x86_64 / amd64 | [DEB](sevenzip-qt_26.06+linux1_amd64.deb) | [tar.xz](7zqt-linux-26.06+linux1-amd64.tar.xz) | [AppImage](7zqt-linux-26.06-experimental-test-x86_64.AppImage) |
| ARM64 / aarch64 | [DEB](sevenzip-qt_26.06+linux1_arm64.deb) | [tar.xz](7zqt-linux-26.06+linux1-arm64.tar.xz) | Hier nicht erzeugt; native Bündelumgebung erforderlich |

Die bestehende AppImage-Namenskonvention wurde beibehalten. Es wird kein GitHub
Release veröffentlicht und keine zusätzliche Buildkennzeichnung eingeführt.
Historische UI5-/UI4-Images im übergeordneten Verzeichnis bleiben unverändert.

[SHA256SUMS](SHA256SUMS) im Downloadverzeichnis prüfen:

```bash
sha256sum -c SHA256SUMS
```

Installation des passenden DEB:

```bash
sudo apt install ./sevenzip-qt_26.06+linux1_amd64.deb
# Auf ARM64 entsprechend die Datei mit _arm64 verwenden.
7zqt-integrate --install
```

Eine bestehende verwaltete AppImage-Integration vor dem Wechsel zu einem nativen
Paket ausdrücklich deinstallieren, damit kein alter Benutzerstarter das Systempaket
überlagert. Persönliche Dateimanager-Einstellungen werden durch die Paketinstallation
nicht verändert; die Einrichtung erfolgt erst mit `7zqt-integrate`.

Das Archiv enthält eine `usr/`-Struktur und nutzt System-Qt. Nach Entpacken
`./usr/bin/7zqt_fm` starten. Die AppImage benötigt ausführbare Dateirechte;
ohne FUSE kann `--appimage-extract-and-run` verwendet werden.

**Geprüft:** x86_64-Build und 80 automatisierte Tests; echter Dolphin-Menüaufruf
unter Xvfb einschließlich Sonderzeichen; ARM64-Build, Dateimanager-Selbsttest und
Archiv-Roundtrip unter QEMU; DEB-Installation auf der x86_64-Buildumgebung;
x86_64-AppImage-Selbsttest.

Die neuen Dateimanager-Adapter sind implementiert, ihre tatsächlichen Sitzungen
werden noch vom Nutzer geprüft. ARM64-Emulation ersetzt keine Hardwareprüfung.

[Build-/Installationsanleitung](../../docs/PACKAGING.md) ·
[Prüfbericht und Grenzen](../../docs/LINUX_EXPANSION_REPORT.md) ·
[Prüfliste](../../docs/TARGET_SYSTEM_CHECKLIST.md)
