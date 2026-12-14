# Changelog

Alle nennenswerten Änderungen an diesem Repository. Format nach [Keep a Changelog](https://keepachangelog.com/de/1.1.0/).

## [Unveröffentlicht]

### Korrigiert

- Überzählige Leerzeichen in Inline-Code entfernt, die bei der Umwandlung aus LaTeX entstanden waren (zum Beispiel `C:\ Windows` statt `C:\Windows`, `^ tree` statt `^tree`, `SUMIF( Bereich;` statt `SUMIF(Bereich;`); in einem `printf`-Beispiel stand `\ n` statt `\n`. Die Codeblöcke waren nicht betroffen.

### Hinzugefügt

- Übungen mit Schritt-für-Schritt-Anleitungen (`uebung.md`) in allen 12 Modulen sowie `werkzeuge-einrichten.md`, `befehle-nicht-bestaetigt.md`, `lehrplan-korrekturen.md`; die Befehle der Module 03 bis 06, 11 und 12 sowie Teile von 01, 02, 08 und 09 wurden in einem Ubuntu-24.04-Container ausgeführt
- Skript als Markdown: `skript.md` und `README.md` in jedem der 12 Modulordner, `docs/skript-einleitung.md` und `docs/skript-quellenverzeichnis.md` (aus der LaTeX-Quelle umgewandelt, 182 Codebeispiele zeichengleich geprüft)
- Lizenzen: MIT für Code (`LICENSE`), CC BY 4.0 für Texte (`LICENSE-DOCS.md`)
