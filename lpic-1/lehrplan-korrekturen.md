# Anmerkungen zum Lehrplan A15

Beim Ausarbeiten und Testen aufgefallene Punkte. Der Lehrplan selbst wurde nach dem Excel-Lehrplan übernommen und danach **nicht** verändert.

| Nr. | Modul | Befund | Vorschlag |
|---|---|---|---|
| 1 | alle | **Ausführung:** Die Skripte liefen im Cloud-Container (Ubuntu 24.04.5, root, kein systemd als init, ohne `/dev/kvm`, ohne `/lib/modules`), nicht in den Hyper-V-VMs des Labors. Alles, was echten Start, Kernelmodule oder systemd braucht, ist gekennzeichnet. | Auf den Labor-VMs wiederholen. |
| 2 | alle | **Quellen und Prüfungsstand:** Gelesen wurden nur die Themenüberschriften von lpi.org (25.11.2026: Prüfungen 101-500 und 102-500, Prüfungsziele Version 5.0). Einzelziele und Gewichtungen wurden nicht gelesen; die Zuordnung der Module zu den Themen ist eine Annahme. | Prüfungsziele auf lpi.org lesen und abgleichen. |
| 3 | alle | **Stunden:** Die „h“-Angaben des Excel-Lehrplans sind als Unterrichtseinheiten zu 45 Minuten übernommen (112 UE entsprechen 84 Stunden); Module, Einheiten und Prioritäten sind unverändert. | Klären, ob „h“ Zeitstunden bedeutet. |
| 4 | 03 | **RPM:** `dnf` und `yum` wurden nicht ausgeführt; der RPM-Teil nutzt das Werkzeug `rpm` auf Ubuntu mit `--root` und `--nodeps`. | Auf einer RPM-Distribution wiederholen. |
| 5 | 08 | **Priorität:** Modul 8 ist Priorität 2 (Benutzeroberflächen); es gibt im Container keinen Desktop. | Bei Zeitmangel weglassen oder auf einer Desktop-VM prüfen. |
| 6 | 10 | **Drucken:** CUPS wurde nicht ausgeführt. | Auf der VM prüfen. |
