# Linux Essentials – Lernskript

Lernskript zum Kurs **Linux Essentials** in zwölf Modulen, von den Grundlagen über Kommandozeile, Dateisystem, Benutzer und Rechte, Textverarbeitung, Paketverwaltung, Prozesse und Netzwerk bis zu Security, Shell-Scripting und Troubleshooting. Jede Lerneinheit wird zusammenhängend und von Grund auf erklärt, mit vollständigen Beispielen, typischen Fehlern und einem Praxisbezug. Am Ende jedes Kapitels stehen Übungsaufgaben, die Lösungen folgen getrennt dahinter.

## Wichtig: Was dieses Repository (noch) ist

- Es enthält das **Skript als Markdown**, ein Kapitel pro Modul (`skript.md`), dazu [Einleitung](docs/skript-einleitung.md) und [Quellenverzeichnis](docs/skript-quellenverzeichnis.md) im Ordner `docs`.
- Je Modul gibt es eine Übung mit Schritt-für-Schritt-Anleitung (`uebung.md`), dazu [Labor und Werkzeuge einrichten](werkzeuge-einrichten.md), [nicht bestätigte Befehle](befehle-nicht-bestaetigt.md) und [Anmerkungen zum Lehrplan](lehrplan-korrekturen.md). Beispieldateien und Testskripte gibt es nicht.
- Laut Skript wurden die Beispiele, soweit es in einer Testumgebung möglich war, auf einem Ubuntu-24.04-System mit Bash ausprobiert; systemabhängige Ausgaben sind Beispielausgaben. Für dieses Repository wurden die Listings **nicht erneut ausgeführt**.
- Befehle, die Daten löschen oder Systembereiche verändern, sind im Text gekennzeichnet. Führen Sie sie nur in einer Übungsumgebung aus, zum Beispiel in einer virtuellen Maschine.
- Inhalt und Beispiele beruhen auf dem Lehrplan und auf fachlicher Recherche. Versionsnummern, Lebenszyklen und Prüfungsversionen ändern sich laufend. Aussagen zu Lizenzen und Compliance sind fachliche Einführungen und keine Rechtsberatung.

## Module

| Modul | Thema | Dauer | Prio | Stand |
|---|---|---|---|---|
| [01](modul-01-linux-open-source/) | Linux und Open-Source-Grundlagen | 6 h | 1 | Skript verfügbar |
| [02](modul-02-installation-boot/) | Installation, Bootprozess und erste Orientierung | 8 h | 1 | Skript verfügbar |
| [03](modul-03-command-line/) | Command Line Grundlagen | 8 h | 1 | Skript verfügbar |
| [04](modul-04-dateisysteme/) | Dateisysteme, Dateien und Verzeichnisse | 8 h | 1 | Skript verfügbar |
| [05](modul-05-benutzer-rechte/) | Benutzer, Gruppen und Rechte | 8 h | 1 | Skript verfügbar |
| [06](modul-06-textverarbeitung-datenstroeme/) | Textverarbeitung und Datenströme | 8 h | 2 | Skript verfügbar |
| [07](modul-07-paketmanagement/) | Softwareverwaltung und Paketmanagement | 6 h | 2 | Skript verfügbar |
| [08](modul-08-prozesse-services/) | Prozesse, Services und Systembetrieb | 8 h | 2 | Skript verfügbar |
| [09](modul-09-netzwerk/) | Netzwerkgrundlagen unter Linux | 8 h | 2 | Skript verfügbar |
| [10](modul-10-security-hardening/) | Security, Hardening und Compliance-Basics | 8 h | 1 | Skript verfügbar |
| [11](modul-11-shell-scripting/) | Shell-Scripting und Automation Grundlagen | 10 h | 2 | Skript verfügbar |
| [12](modul-12-troubleshooting-backup/) | Troubleshooting, Backup, Migration und Prüfungsvorbereitung | 10 h | 1 | Skript verfügbar |

Die Dauer ist die geplante Dauer laut Skript; bei einigen Modulen weicht die Summe der Lerneinheiten leicht davon ab, das steht im jeweiligen Kapitel. Priorität: 1 = höchste.

## Lizenz

- **Code** (Beispieldateien und Skripte, falls das Repository solche enthält): [MIT-Lizenz](LICENSE)
- **Texte** (die Modul-READMEs, die Kapitel `skript.md` und die Dateien unter `docs/`): [CC BY 4.0](LICENSE-DOCS.md)
- **Nicht von diesen Lizenzen erfasst:** Inhalte des Lehrplans, auf dem das Skript aufbaut („Linux Essentials“). Er ist die Quelle der Themen; für ihn gelten die Bedingungen seines Herausgebers. Das betrifft auch die Tabellen der Lerneinheiten am Anfang der Kapitel `skript.md`.
- Linux ist eine Marke von Linus Torvalds. Andere genannte Produkt- und Distributionsnamen sind Marken ihrer jeweiligen Inhaber.

Autor: AnsibleArtisan4711
