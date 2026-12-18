# Werkzeuge einrichten (RHEL-Familie)

*Erstellt am 18.12.2026. Die Übungen wurden im Cloud-Container ausgeführt (Ubuntu 24.04, rpm 4.18.2, systemd 255, nginx 1.24, OpenSSL 3.0, Podman 4.9, Ansible core 2.22, Python 3.13). Es stand kein RHEL- oder AlmaLinux-System zur Verfügung.*

## Was du brauchst

| Was | Wofür |
|---|---|
| Ubuntu 24.04 (VM oder WSL) | alle ausgeführten Übungen |
| AlmaLinux 9 oder RHEL 9 in einer VM (optional) | die nicht ausgeführten Schritte (`dnf`, SELinux, firewalld) nachvollziehen |
| Administratorrechte | Loop-Geräte, LVM, `mount` (Modul 07) |
| `rpm`, `nginx`, `openssl`, `ansible-core`, `git`, `rsync` | Module 03, 09, 11, 12 |
| `xfsprogs`, `lvm2`, `acl`, `sudo`, `fail2ban` | Module 04, 07, 08 |
| `podman`, `buildah`, `qemu-utils`, `cloud-init` | Modul 10 |

Installation unter Ubuntu: `sudo apt install rpm nginx openssl ansible-core git rsync xfsprogs lvm2 acl sudo fail2ban podman buildah qemu-utils cloud-init`.

## Regeln

Alle Daten sind erfunden. Es werden nur Übungsdateien und Image-Dateien verwendet; keine Systemdateien ändern. In einer WSL-Umgebung können `mount -o loop`, LVM und `systemd-analyze` eingeschränkt sein. Schlüssel und Zertifikate der Übung nie in ein Repository legen.

## Aufräumen

Jede Übung löscht ihren Ordner `~/rh-NN`; Hilfsprozesse (Webserver, Testdienst) werden beendet, Loop-Geräte freigegeben.
