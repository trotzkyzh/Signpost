# BrowserWahl

Eine winzige native macOS-App: Als Standardbrowser eingerichtet, öffnet sie bei jedem angeklickten Link ein kleines Popup beim Mauszeiger, in dem du wählst, mit welchem Browser der Link aufgehen soll.

## Funktionen

- Popup mit den Icons der gewählten Browser, oben die Domain des Links
- Auswahl per Klick, mit den Tasten **1, 2, 3 …** oder dem Anfangsbuchstaben
- **Esc** oder ein Klick daneben bricht ab
- Einstellungen (Doppelklick auf die App): Browser an- und abwählen, Reihenfolge mit ↑ ↓ festlegen, als Standardbrowser festlegen
- Neu installierte Browser erscheinen automatisch in den Einstellungen
- Ist nur ein Browser gewählt, öffnet sich der Link direkt dort
- Kein Dock-Symbol, beendet sich nach der Wahl wieder

## Bauen

Benötigt macOS 13 oder neuer und die Xcode Command Line Tools (`swiftc`).

```bash
./build.sh
cp -R build/BrowserWahl.app ~/Applications/
```

Danach BrowserWahl per Doppelklick öffnen und «Als Standardbrowser festlegen» wählen.

## Lizenz

MIT – siehe [LICENSE](LICENSE).

© 2026 timmelsjoch SW productions
