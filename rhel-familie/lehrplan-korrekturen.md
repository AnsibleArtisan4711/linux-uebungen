# Anmerkungen zum Lehrplan RHEL-Familie (A18)

Beim Ausarbeiten aufgefallene Punkte zur Excel-Vorlage „Lehrplan - RHEL-Familie (Red Hat Enterprise Linux & AlmaLinux).xlsx“. Die Vorlage hat **12 Module mit 120,75 Stunden** (entspricht etwa 161 Unterrichtseinheiten zu 45 Minuten); die Ausarbeitung nutzt wie die übrigen Kurse 108 Unterrichtseinheiten je Kurs (12 mal 9).

| Nr. | Modul | Befund | Vorschlag |
|---|---|---|---|
| 1 | alle | **Umfang:** Die Vorlage hat 120,75 Stunden in zwölf Modulen mit sehr allgemein gehaltenen Detailzeilen. Je Modul wurden neun Unterrichtseinheiten ausgearbeitet (Übung je Modul, Lehrplan-Einheiten auf 8 Teile verteilt). | Zeiten in `lehrplan.md` auf neun Einheiten umgerechnet; Originalstunden in der Excel-Vorlage. |
| 2 | alle | **Prioritäten:** Module 1 bis 9 haben Priorität 1, die Module 10 bis 12 Priorität 2. | übernommen. |
| 3 | alle | **Stellvertreter:** Es stand kein RHEL oder AlmaLinux zur Verfügung; die Übungen laufen auf Ubuntu 24.04. | RHEL-Befehle als nicht ausgeführt gekennzeichnet; siehe `befehle-nicht-bestaetigt.md`. |
| 4 | 01, 12 | **Versionen und Termine:** Die Vorlage nennt keine Versionsnummern; Lifecycle-Daten ändern sich. | Übungen verwenden Platzhaltertermine; Termine von der Herstellerseite ablesen. |
| 5 | 08 | **SELinux:** Die Vorlage behandelt SELinux sehr kurz; im Container gibt es keinen SELinux-Betrieb. | Auswertung von Meldungen mit Python; Befehle nicht ausgeführt. |
| 6 | 09 | **Webserver:** In RHEL ist `httpd` (Apache) üblich; im Container wurde `nginx` verwendet. | Konfigurationsnamen weichen ab; beim Nachbau `httpd` verwenden. |
| 7 | alle | **Fachliche Durchsicht:** Die Texte wurden nicht von einer Fachperson durchgesehen; die Red-Hat-Dokumentation wurde nicht gelesen. | Durchsicht durch eine Fachperson oder Prüfung auf einem RHEL-System. |
