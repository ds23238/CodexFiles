# Übergabe in ein eigenständiges Fork-Repository

**Historische UI5-Importvorlage:** Der neuere [Linux-Ausbau](LINUX_EXPANSION_REPORT.md) ergänzt eine zweite Patchdatei und `cmake/`. Vor einem aktuellen Fork-Import diese Vorlage einschließlich Kopierliste und Commit-Nachricht aktualisieren; die folgenden UI5-Befehle nicht unverändert auf den neuen Stand übertragen.

Stand: 15.11.2026, Implementierung einschließlich UI5. Diese Anleitung erstellt selbst kein Repository, veröffentlicht nichts und führt keinen Release durch. Das Ziel ist ein erster zusammengefasster Änderungscommit **auf erhaltener Upstream-Historie**. Die sachfremde CodexFiles-Historie wird nicht übernommen.

Die vollständige vorbereitete Commit-Nachricht steht in [FORK_INITIAL_COMMIT_MESSAGE.txt](FORK_INITIAL_COMMIT_MESSAGE.txt). Sie beschreibt den erreichten Stand seit Beginn dieser Arbeit, einschließlich Herkunft, Tests und offener Grenzen. Sie ist eine Vorlage für den späteren Import; Anpassungen beim tatsächlichen Umzug müssen darin nachgetragen werden.

## 1. Festgelegte Quellen

- Qt-Basis: `https://github.com/MSteam/7zip-qt.git`, Commit `9704bf4ac770f1491d24381afc09b801cd4ea4a8`.
- Integrierte Engine: offizielles 7-Zip 26.06, Commit `d3296e39e1f1f92c7b41c0c3848e65640428d42d`.
- Gemeinsame Engine-Basis: `8c63d71ff886bda90c86db28466287f977374237` (26.01).
- Letzter Implementierungscommit in CodexFiles: `6458e0651387293be4c83b89c376ab4fa7d3c6a9` (UI5). Diese Übergabedokumente und die Korrektur des Patch-Prüfsummenmanifests kamen anschließend hinzu.
- Vollständiger Quellpatch: `7zqt-linux/patches/0001-linux-engine2606.patch`.
- SHA256 dieses UI5-Patches: `7507f93c41d5a8422269318b0cafc76db0a5379ae6aeb0f3b6cfd3b457d2d4c0`.

Der Patch enthält auch Binärdaten für das eingebettete PNG. Deshalb die Datei unverändert mit `git apply` anwenden; kein Kopieren aus einer Browseransicht. Er beschreibt **278 geänderte Dateien, 10.208 hinzugefügte und 7.090 entfernte Textzeilen**, zusätzlich zu unserem Begleitmaterial. Der größte Anteil ist das offizielle Engine-Update, keine selbst neu geschriebene Engine. Ein Großteil der Qt-Funktionen existierte bereits im Referenzprojekt.

Für einen späteren Umzug nach weiteren Änderungen zuerst den dann gewünschten CodexFiles-Commit fixieren, Patch/Prüfsumme und diese Beschreibung aktualisieren. Nicht ungeprüft einen neueren Upstream-HEAD als Basis verwenden. Der erste Import bleibt auf dem geprüften Pin; das Nachziehen neuerer Upstream-Commits ist ein eigener Schritt.

## 2. Welche Verzeichnisse werden committed?

Der neue Fork enthält den vollständigen ursprünglichen Quellbaum mit seiner Historie. Es wird kein leeres Repo mit einem kopierten Unterordner angelegt.

| Quelle | Ziel im Fork | Behandlung |
|---|---|---|
| Vollständiger MSteam/7zip-qt-Quellbaum am Pin | Repo-Hauptverzeichnis | Unveränderte Upstream-Dateien bleiben durch die Historie vorhanden |
| Quellpatch aus CodexFiles | `.gitattributes`, `C/`, `CPP/`, `DOC/`, `Lang/`, `CMakeLists.txt` | Patch anwenden; damit werden die wirklichen Quelländerungen committed |
| `7zqt-linux/integration/` | `linux/integration/` | Alle Python-Adapter, Installer, Migration und SVG-Assets |
| `7zqt-linux/packaging/` | `linux/packaging/` | AppRun, Desktop-Datei, Icons, Dockerfile, Builder und Tool-Lock |
| `7zqt-linux/scripts/` | `linux/scripts/` | Übernehmen; Bootstrap und Build auf Quellbaum im Fork umstellen, siehe unten |
| `7zqt-linux/tests/` | `linux/tests/` | Einschließlich UI3-Fixtures, Dialogaudit, nativer und AppImage-Tests |
| `7zqt-linux/docs/` | `linux/docs/` | Berichte, echte Belege, Screenshots und diese Übergabe; historische Angaben als historisch belassen |
| `7zqt-linux/LICENSES/` | `linux/LICENSES/` | Zusätzliche gebündelte Lizenztexte; Upstream-Lizenzen ebenfalls erhalten |
| `7zqt-linux/patches/` | `linux/patches/` | Eingefrorener Importnachweis samt SHA256; nach Import nicht mehr die aktive Quelle |
| `7zqt-linux/README.md`, `LICENSE_NOTICES.md`, `upstream.lock`, `.gitignore` | Gleichnamig unter `linux/` | Buildpfade und Downloadhinweise aktualisieren |
| `.github/workflows/7zqt-linux.yml` | `.github/workflows/7zqt-linux.yml` | Separaten eigenen Workflow übernehmen und Pfade anpassen; vorhandene Upstream-Workflows erhalten |
| Kurzer neuer Einstieg | `README-linux.md` im Repo-Hauptverzeichnis | Auf `linux/README.md`, Herkunft und experimentellen Status verweisen; Upstream-README erhalten |

**Nicht übernehmen:** CodexFiles-`.git`, andere Projekte aus CodexFiles, den alten Ordner `7zqt-plasma6/`, `work/`, `dist/`, CMake-/Ninja-Ausgaben, lokale Download-/Wine-Verzeichnisse, Python-Caches, Zugangsdaten, AppImage-Tool-Binaries oder die Test-AppImages. Die alten Testdateien bleiben in CodexFiles erreichbar. Im neuen Repo gibt es vorerst weder `test-builds/` noch ein Release-Asset. Die Test-Fixtures unter `tests/fixtures/ui3/` sind dagegen wichtig: Sie prüfen echte Altinstallationsmigration und werden mitgenommen.

Das bisherige projektweite `SHA256SUMS` wird nicht kopiert: Es verweist auf alte relative Pfade und ausgeschlossene Test-Binaries. `patches/SHA256SUMS` bleibt erhalten. Bei späteren Veröffentlichungen ein neues Manifest für die tatsächlich angebotenen Artefakte erstellen.

## 3. Importbefehle (noch kein Push)

Voraussetzung: vollständiger lokaler CodexFiles-Checkout mit den Übergabedokumenten, Git und Python 3. Die Beispiele werden im Elternverzeichnis von `CodexFiles/` ausgeführt. `$FORK` muss ein **neuer, noch nicht vorhandener** Pfad sein. Der Name des späteren GitHub-Forks ist noch nicht festgelegt.

```bash
set -euo pipefail
CODEXFILES="$(realpath ./CodexFiles)"
PROJECT="$CODEXFILES/7zqt-linux"
FORK="$PWD/7zip-qt-linux"
export CODEXFILES PROJECT FORK

test ! -e "$FORK"
(cd "$PROJECT" && sha256sum -c patches/SHA256SUMS)
git clone https://github.com/MSteam/7zip-qt.git "$FORK"
git -C "$FORK" switch -c linux-ui5 9704bf4ac770f1491d24381afc09b801cd4ea4a8
git -C "$FORK" apply --check "$PROJECT/patches/0001-linux-engine2606.patch"
git -C "$FORK" apply "$PROJECT/patches/0001-linux-engine2606.patch"

python3 - <<'COPY'
import os, shutil
from pathlib import Path
project=Path(os.environ['PROJECT']); fork=Path(os.environ['FORK'])
target=fork/'linux'
target.mkdir()  # Refuse an existing support directory.
for name in ('integration','packaging','scripts','tests','docs','LICENSES','patches'):
    shutil.copytree(project/name,target/name,
        ignore=shutil.ignore_patterns('__pycache__','*.pyc'))
for name in ('README.md','LICENSE_NOTICES.md','upstream.lock','.gitignore'):
    shutil.copy2(project/name,target/name)
workflow=fork/'.github/workflows/7zqt-linux.yml'
if workflow.exists():raise SystemExit('Workflow collision: review before replacing')
workflow.parent.mkdir(parents=True,exist_ok=True)
shutil.copy2(Path(os.environ['CODEXFILES'])/'.github/workflows/7zqt-linux.yml',workflow)
(fork/'README-linux.md').write_text(
    '# 7-Zip Qt Linux work\n\n'
    'Experimental Linux changes on top of MSteam/7zip-qt and 7-Zip 26.06.\n'
    'See [Linux build, integration and acceptance](linux/README.md).\n'
    'Full current desktop-session acceptance remains incomplete.\n')
COPY
```

Der Patch ist damit bereits im tatsächlichen Fork-Quellbaum angewandt. `linux/patches/` ist nur noch Herkunftsnachweis. Niemals den Gesamtpatch zusätzlich über die schon gepatchten Dateien legen.

## 4. Build- und CI-Pfade vor dem Commit umstellen

Die bisherige Abgabe war ein Rekonstruktionspaket: `scripts/build.sh` erzeugte einen zweiten Upstream-Checkout unter `work/source`. Im Fork müssen Builds die **versionierten Dateien des Forks** verwenden. Sonst würden spätere Quelländerungen versehentlich nicht gebaut.

Der folgende Adapter ersetzt den bisherigen Klon-/Patch-Bootstrap durch eine Prüfung des vorhandenen Quellbaums. Die Tests und der AppImage-Builder bleiben im bisherigen Begleitlayout unter `linux/`.

```bash
python3 - <<'ADAPT'
import os
from pathlib import Path
fork=Path(os.environ['FORK']); support=fork/'linux'
p=support/'scripts/build.sh'
s=p.read_text()
old='SOURCE="${1:-$ROOT/work/source}"'
assert old in s
s=s.replace(old,'SOURCE="${1:-$(cd "$ROOT/.." && pwd -P)}"')
p.write_text(s)
p=support/'scripts/bootstrap.sh'
p.write_text('''#!/usr/bin/env bash
# The fork itself is the source; the import patch is provenance only.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
SOURCE="${1:-$(cd "$ROOT/.." && pwd -P)}"
[[ -f "$SOURCE/CMakeLists.txt" && -d "$SOURCE/CPP/7zip/UI/Qt" && -d "$SOURCE/Lang" ]]
echo "Using versioned fork source: $SOURCE"
''')
p=fork/'.github/workflows/7zqt-linux.yml'
s=p.read_text().replace('working-directory: 7zqt-linux','working-directory: linux')
s=s.replace("paths: ['7zqt-linux/**', '.github/workflows/7zqt-linux.yml']",
    "paths: ['C/**', 'CPP/**', 'DOC/**', 'Lang/**', 'CMakeLists.txt', '.gitattributes', 'linux/**', '.github/workflows/7zqt-linux.yml']")
s=s.replace('work/build work/source','work/build ..')
s=s.replace('path: 7zqt-linux/work/evidence','path: linux/work/evidence')
p.write_text(s)
ADAPT
```

Anschließend `linux/README.md` redaktionell aktualisieren:

- Clone-URL auf das tatsächlich angelegte Fork-Repository, Einstieg `cd REPO/linux`.
- `bash scripts/build.sh` baut jetzt `..`; explizite Audit-/Matrix-Aufrufe verwenden `work/build .. OUT`.
- Links auf nicht übernommene `test-builds/` entfernen oder als historische absolute CodexFiles-Links kennzeichnen. Keinen neuen Download oder Release behaupten.
- Alte Repository-Verweise in **historischen** Berichten erhalten; am Anfang auf ihren historischen Charakter hinweisen. Aktuelle Einstiege auf die neue Struktur ausrichten.
- `LICENSE_NOTICES.md` erläutert nun den versionierten Fork-Quellbaum; Lock und Patch bleiben Importherkunft.
- `docs/acceptance.json` behält `overall: BLOCKED`. Verschobene/veränderte Buildskripte und späterer Code sind ein neuer Prüfstand. Nicht nur den Digest ändern, um historische Nachweise künstlich gültig erscheinen zu lassen. Nach neuen Prüfungen neue Belege und Digest eintragen; offene Sitzungs-Gates bleiben offen.
- Die vorhandenen Upstream-Workflows prüfen: Eigenen Linux-Workflow ergänzen, keine sachfremden Upstream-Pipelines löschen oder pauschal überschreiben. Release-/Upload-Workflows vor Aktivierung auf den gewünschten Veröffentlichungsprozess abstimmen.

`linux/upstream.lock` pinnt weiterhin die ursprüngliche Herkunft, nicht den jeweils aktuellen Fork-HEAD. Der laufende Git-Commit ist künftig der maßgebliche Stand des Fork-Quellcodes.

## 5. Vor Commit prüfen

Im neuen Fork aus `linux/`:

```bash
bash scripts/build.sh
bash scripts/test.sh
bash tests/dialog-audit.sh work/build .. work/audit
bash tests/dialog-matrix.sh work/build .. work/evidence
bash tests/language-startup.sh work/build ..
bash tests/dialog-wayland.sh work/build work/evidence
# Mit System-PyGObject und passendem Nautilus-Typelib:
SEVENZIP_BUILD="$PWD/work/build" SEVENZIP_GI_TESTS=1 QT_QPA_PLATFORM=offscreen   python3 -m unittest discover -s tests -v
```

Abhängigkeiten siehe bisherige README und Workflow. Der AppImage-Builder kann später aus `linux/` ausdrücklich einen Testbuild erstellen:

```bash
bash packaging/build-appimage.sh --test-build .. work/build dist
```

Das baut keinen Produktionsrelease. Vor Übernahme eines **neu gebauten** Images dessen eigene Icon-, Installer-, Backend-, Lebenszyklus- und GUI-Tests ausführen. Die UI5-Belege aus CodexFiles bescheinigen die dortige Datei und nicht automatisch eine neu gebaute Datei aus dem umgezogenen Repository.

Die Zahlen in der Commit-Vorlage beziehen sich auf tatsächlich durchgeführte bisherige Prüfungen. Ergebnisse des späteren Imports gesondert ergänzen; bei Fehlschlägen Beschreibung und Status korrigieren.

## 6. Explizit stagen und Commit-Nachricht verwenden

Aus dem Repo-Hauptverzeichnis des Forks:

```bash
cd "$FORK"
git config user.name ds23238
git config user.email 336712489+ds23238@users.noreply.github.com

git add -- .gitattributes C CPP DOC Lang CMakeLists.txt linux   README-linux.md .github/workflows/7zqt-linux.yml
git diff --cached --stat
git diff --cached --name-status
git diff --cached --check
# Insbesondere: keine AppImages, build/work/dist-Verzeichnisse oder Zugangsdaten.
git diff --cached --name-only

git commit -F linux/docs/FORK_INITIAL_COMMIT_MESSAGE.txt
git show -s --format=fuller HEAD
```

Upstream-Historie und Autoren bleiben erhalten. Der neue Commit verwendet den korrekten GitHub-Noreply-Autor. Die Commit-Nachricht nennt Upstream und offizielle Engine ausdrücklich; das Engine-Update und geerbte Qt-Funktionen werden nicht als eigene Neuerfindung ausgegeben.

Das Projekt enthält einen eingefrorenen Patch als Nachweis. `git diff --check` kann innerhalb dieser Patch-Datei Leerraum in Diff-Kontextzeilen melden. Nicht blind Diff-Kontext oder Binärpatchdaten umformatieren; den ursprünglichen Quellpatch separat mit `git apply --check` auf dem Pin prüfen.

## 7. GitHub-Fork später verbinden

Im GitHub-Konto einen tatsächlichen Fork von `MSteam/7zip-qt` anlegen, wenn die GitHub-Fork-Beziehung gewünscht ist. Ein bloßes neues leeres Repository mit gleichen Dateien hat diese Beziehung nicht automatisch. Keinen bereits vorhandenen Zielbranch überschreiben und keinen Force-Push verwenden.

Erst wenn der tatsächliche Zielname feststeht, das bisherige `origin` in `upstream` umbenennen, den eigenen Fork als neues `origin` hinzufügen und **den neuen Branch `linux-ui5`** dorthin pushen. Wenn der GitHub-Fork bereits einen neueren `main` besitzt, bleibt dieser unangetastet; den Importbranch separat prüfen und anschließend den gewünschten Default-/Integrationsbranch festlegen. Keine CodexFiles-Commits cherry-picken: Sie enthalten die falsche Repository-Struktur und teils große Test-Binaries.

Eine Aufteilung in kleinere zukünftige Upstream-PRs (Engine, Übersetzungen, Icons, Integration) bleibt möglich. Der hier beschriebene eine Importcommit bewahrt zunächst unseren überprüfbaren Gesamtstand; Veröffentlichungs- und Produktionsfreigabe sind weiterhin separate Schritte.

## Prüfung dieser Anleitung

Die Bash-Beispiele und Python-Heredocs wurden auf Syntax geprüft. COPY und ADAPT wurden zusätzlich gegen einen temporären Checkout des ursprünglichen Pins mit tatsächlich angewandtem UI5-Patch ausgeführt. Verifiziert wurden Quellbaumzuordnung, Workflow-Pfade, erhaltene UI3-Fixtures und der Ausschluss von AppImages/Test-Builds. [Prüflog](logs/fork-guide-verification.log). Dabei wurde kein vollständiger Neuaufbau und kein neuer Binärbuild durchgeführt.

Bei dieser Übergabe wurde außerdem das veraltete `patches/SHA256SUMS` auf den bereits vorhandenen UI5-Patch korrigiert. Der Quellpatch und die UI5-AppImage ändern sich dadurch nicht. Das projektweite Manifest und der von der Metadatenkorrektur betroffene Quelldigest wurden nachgeführt; die Produktions-Gates bleiben gesperrt.
