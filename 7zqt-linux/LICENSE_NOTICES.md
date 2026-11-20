# Herkunft und Lizenzen

Quellen werden über `upstream.lock`, `scripts/bootstrap.sh` und die versionierte
Patchserie vollständig rekonstruierbar bereitgestellt. Alle bestehenden Copyright-
und Lizenzvermerke bleiben erhalten.

- 7-Zip 26.06: Copyright (C) 1999–2026 Igor Pavlov. LGPL 2.1 oder später,
  BSD-Ausnahmen, Public-Domain-Dateien und unRAR-Einschränkung gemäß
  `LICENSES/License.txt`, `copying.txt` und `unRarLicense.txt`.
- Qt/Linux-Port: MSteam/7zip-qt, festgelegter Commit in `upstream.lock`.
  Der Port übernimmt die Lizenzzuordnung des Quellbaums. Die Qt-Quelldateien
  und ursprünglichen Kommentare werden nicht ersetzt oder entfernt.
- Dolphin-Bridge, Installer, AppRun und Ausgangslayout stammen aus dem vom
  Auftraggeber bereitgestellten Prototyp-Paket (15.11.2026), hier geprüft und
  überarbeitet. Neue Projektänderungen und Tests unter LGPL-2.1-or-later;
  bestehende Rechte und Vermerke werden dadurch nicht eingeschränkt.
- Build-/Testumgebung: Debian 13, Qt 6.8.2, KDE Frameworks 6.13,
  Dolphin 25.04.3. Das experimentelle Test-AppImage bündelt Qt/Python und benötigte Bibliotheken.
  Ihre Debian-Lizenztexte werden darin mitgeliefert; im Runner liegen sie
  in der Testumgebung unter `/usr/share/doc/<Paket>/copyright`.

Vor einer Binärauslieferung sind die tatsächlichen gebündelten Qt-, Python-,
Systembibliotheks-, Icon-, Plugin- und AppImage-Tool-Versionen samt vollständiger
Lizenztexte und zugehöriger Quellenangebote zu erfassen. Die vorliegende
Quellabgabe ersetzt diesen Paket-Lizenzreview nicht. Für LGPL-Bibliotheken müssen
Austausch/Relinking und die erforderlichen Quelltexte/Anleitungen möglich sein.
Die unRAR-Komponenten dürfen nicht zur Entwicklung eines RAR-Kompressors dienen.

Screenshots unter `docs/SCREENSHOTS/` stammen aus tatsächlich ausgeführten
Tests. Auf ausdrücklichen Wunsch des Auftraggebers werden diese vorhandenen
Aufnahmen zusätzlich unverändert unter `referenzbilder/` bereitgestellt.
Die dortigen sechs Original-Referenzbilder zeigen 7-Zip 26.06 unter Wine,
keine native Windows-Sitzung; Herkunft und Aufnahmebedingungen sind dokumentiert.
