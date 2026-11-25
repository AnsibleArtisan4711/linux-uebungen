# Anmerkungen zum Lehrplan A16

Beim Ausarbeiten und Testen aufgefallene Punkte. Der Lehrplan selbst wurde nach dem Excel-Lehrplan übernommen und danach **nicht** verändert.

| Nr. | Modul | Befund | Vorschlag |
|---|---|---|---|
| 1 | alle | **Ausführung:** Die Skripte liefen im Cloud-Container (Ubuntu 24.04.5, root, kein systemd als init, ohne Kernelmodule), nicht in den Hyper-V-VMs des Labors. Nicht ausführbare Teile (Kernelbau, RAID, LVM-Volumes, Bonding, VLAN, NFS, LDAP-Anmeldung, Mailbetrieb) sind gekennzeichnet. | Auf den Labor-VMs wiederholen. |
| 2 | alle | **Quellen und Prüfungsstand:** Gelesen wurden nur die Themenüberschriften von lpi.org (25.11.2026: Prüfungen 201-450 und 202-450, Prüfungsziele Version 4.5). Einzelziele und Gewichtungen wurden nicht gelesen; die Zuordnung der Module zu den Themen ist eine Annahme. | Prüfungsziele auf lpi.org lesen und abgleichen. |
| 3 | alle | **Stunden:** Die „h“-Angaben des Excel-Lehrplans sind als Unterrichtseinheiten zu 45 Minuten übernommen (110 UE); Module, Einheiten und Prioritäten sind unverändert. | Klären, ob „h“ Zeitstunden bedeutet. |
| 4 | 04 | **Dateisystemgröße:** XFS verlangt mindestens 300 MB; das Image ist 320 MB groß. | In der VM echte Partitionen verwenden. |
| 5 | 10 | **LDAP:** Der Excel-Lehrplan von LPIC-2 enthält LDAP nicht gesondert; der Stoff steht hier in Modul 10 (Netzwerk-Clients). | Mit den Prüfungszielen abgleichen. |
| 6 | 12 | **Priorität:** Modul 12 ist Priorität 3 und entfällt bei Zeitmangel zuerst. | Bei Zeitmangel weglassen. |
