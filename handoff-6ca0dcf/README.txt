Bibliotheks-Repositories und fertige Artefakte

lyricsfile.bundle und lyricsbridge.bundle enthalten jeweils die vollständige
Git-Historie inklusive aller vorhandenen Referenzen. Wiederherstellen:
  git clone lyricsfile.bundle lyricsfile
  git clone lyricsbridge.bundle lyricsbridge

Die Bindings-Archive in denselben übergeordneten Ordner entpacken. Sie ergänzen
build/ und bindings/ im jeweiligen Bibliotheksordner. Native Bibliotheken und
Node-Addons sind für Linux x86_64 gebaut. Browser-WASM ist plattformunabhängig.
Python- und Dart-Bindings verwenden die native .so; Umgebungsvariablen und
Bibliothekspfade sind in den mitgelieferten Repository-READMEs dokumentiert.
Es werden keine nativen Windows-Python-/Node-/Dart-Bindings behauptet.

Verso: portable Linux-Datei im TAR, portable Windows-EXE im ZIP sowie statische
Web-App im TAR. Alle drei App-Artefakte stammen aus dem vollständig grünen Lauf:
https://github.com/ds23238/Verso/actions/runs/42526776205

Linux benötigt WebKitGTK/GTK, Windows benötigt WebView2. Keine Installer.
SHA256SUMS enthält die Prüfsummen aller Lieferdateien.
