# Quellenverzeichnis

> **Hinweis:** Teil des Skripts „Linux Essentials – Lernmodule“, aus der LaTeX-Quelle in Markdown umgewandelt. Die Kapitel zu den Modulen stehen als `skript.md` in den Modulordnern.

Das Verzeichnis trennt Seiten, die für dieses Skript *tatsächlich abgerufen* wurden (Abrufdatum 24.10.2026), von Quellen, die *weiterführend* sind, aber nicht abgerufen wurden. Aussagen im Skript, die nur auf allgemeinem Fachwissen beruhen, sind keine zitierten Fakten. Rechtliche Hinweise sind *keine Rechtsberatung*.

## Tatsächlich abgerufen (Stand: alle 12 Module)

- Debian-Projekt: Errata zu Debian 13 „trixie“, <https://www.debian.org/releases/stable/errata.en.html> (aktuelle stabile Version und jüngster Point Release).

- Ubuntu: Release Notes 26.04 LTS, <https://documentation.ubuntu.com/release-notes/26.04/> (Erscheinungsdatum, Supportdauer).

- Ubuntu Discourse: Ankündigung Ubuntu 26.04 LTS, <https://discourse.ubuntu.com/t/ubuntu-26-04-resolute-raccoon-lts-released/80833> (Lebenszyklus, Sicherheitsmerkmale).

- Ubuntu: Release Notes 25.10, <https://documentation.ubuntu.com/release-notes/25.10/> (rust-coreutils, sudo-rs).

- kernel.org: Versionsübersicht, <https://kernel.org/finger_banner> (Mainline, Stable, Longterm).

- Linux Professional Institute: Linux Essentials Exam 010 Objectives, <https://www.lpi.org/our-certifications/exam-010-objectives/> (Version 2.0, Code 010-200, 40 Fragen in 60 Minuten).

- LPI Wiki: Linux Essentials Objectives V2.0, <https://wiki.lpi.org/wiki/Linux_Essentials_Objectives_V2.0> (Themen und Prüfungsziele).

- Red Hat: Enterprise Linux Life Cycle, <https://access.redhat.com/pt/support/policy/updates/errata> (Aufbau des Lebenszyklus; konkrete Daten wurden nicht abgerufen).

- Filesystem Hierarchy Standard 3.0 (Textfassung bei Debian), <https://www-fastly.debian.org/doc/packaging-manuals/fhs/fhs-3.0.txt> (Beschreibung der Verzeichnisse; es wurden die ersten 100 000 Zeichen gelesen).

- systemd: `bootup(7)`, <https://man7.org/linux/man-pages/man7/bootup.7.html> (Bootphasen und Targets).

- GNU GRUB Manual 2.14, <https://www.gnu.org/software/grub/manual/grub/grub.html> (Einführung, `grub.cfg`; die ersten 100 000 Zeichen gelesen).

- Debian Handbuchseiten systemd (trixie), <https://dyn.manpages.debian.org/trixie/systemd/index.html> (Namen von `hostnamectl`, `timedatectl`, `localectl`, `loginctl`; ohne Beschreibungen).

- systemd-Projekt: The Case for the /usr Merge, <https://systemd.io/THE_CASE_FOR_THE_USR_MERGE/>.

- Admin Magazine: Bash 5.3 Now Available, <https://www.admin-magazine.com/layout/set/print/News/Bash-5.3-Now-Available> (Meldung vom 24.07.2025; Drittquelle).

- Ubuntu Security Documentation: Password hashing, <https://documentation.ubuntu.com/security/security-features/cryptography/password-hashing/> (yescrypt seit 22.04 LTS).

- Fedora Project Wiki: Use yescrypt as default hashing method for shadow, <https://www.fedoraproject.org/wiki/Changes/yescrypt_as_default_hashing_method_for_shadow> (Fedora 35, Präfix `$y$`).

- LinuxConfig: Understanding sudo-rs on Ubuntu 26.04, <https://linuxconfig.org/understanding-sudo-rs-on-ubuntu-26-04> (Drittquelle, kein offizielles Projekt; Angaben zu Unterschieden unter Vorbehalt).

- Ubuntu Server Documentation: Firewalls (Quelltext der Seite), <https://ubuntu.com/server/docs/_sources/how-to/security/firewalls.md.txt> (ufw-Grundlagen, Modul 10).

- firewalld-Projekt: Concepts, <https://firewalld.org/documentation/concepts> (Zonen, Dienste, Modul 10).

- GDPR-Text: Artikel 32 DSGVO, <https://gdpr-text.com/de/read/article-32> (Sicherheit der Verarbeitung; keine Rechtsberatung).

- Wirtschaftskammer Österreich: Cybersicherheitsgesetz NISG 2026, <https://www.wko.at/oe/oesterreich/cybersicherheitsgesetz-nisg-2026> (Überblick; keine Rechtsberatung).

- Arch Linux Manpages: `sshd_config(5)`, <https://man.archlinux.org/man/sshd_config.5.en> (Optionen für das SSH-Hardening, Modul 10).

- OSTechnix: DNF5 package manager introduction, <https://ostechnix.com/dnf5-package-manager-introduction/> (DNF5 als Standard seit Fedora 41; Drittquelle, Modul 7).

- Debian Handbuchseiten: `sources.list(5)` (trixie), <https://manpages.debian.org/trixie/apt/sources.list.5.en.html> (deb822-Format, `Signed-By`, Modul 7).

- man7.org: `journalctl(1)`, <https://www.man7.org/linux/man-pages/man1/journalctl.1.html> (Zeitformate, `-u`, `-p`, `-b`, `-f`; Modul 8).

- Debian Handbuchseiten: `crontab(5)` (testing), <https://manpages.debian.org/testing/cron/crontab.5.en.html> (Zeitfelder, `@reboot`, Tag/Wochentag-Regel, `MAILTO`, Prozentzeichen; Modul 8).

- GNU Bash Reference Manual: The Set Builtin, <https://www.gnu.org/software/bash/manual/html_node/The-Set-Builtin.html> (`-e`, `-u`, `pipefail`; Modul 11).

- mankier.com: `systemd-resolved.service(8)`, <https://www.mankier.com/8/systemd-resolved.service> (Stub `127.0.0.53`, `stub-resolv.conf`; Mirror der Handbuchseite, Modul 9).

- Rubenerd: OpenSSH 9.0 released with scp changes, <https://rubenerd.com/openssh-9-0-released-with-scp-changes> (`scp` nutzt SFTP; Drittquelle, Modul 9).

- Ansible-Dokumentation, Einführung (Mirror bei w3cub), <https://docs.w3cub.com/ansible/getting_started/introduction> (agentenlos, SSH, YAML, Idempotenz; Modul 11).

- HashiCorp: What is Infrastructure as Code with Terraform?, <https://developer.hashicorp.com/terraform/tutorials/aws-get-started/infrastructure-as-code> (deklarativ, Ablauf, State; Modul 11).

## Versuchte, aber nicht verfügbare Seiten

Die Seiten <https://www.lpi.org/our-certifications/linux-essentials-overview/>, <https://refspecs.linuxfoundation.org/fhs> (Zugriff verweigert), <https://learning.lpi.org/en/learning-materials/010-200/> sowie die Seiten <https://www.gnu.org/philosophy/free-sw.html>, <https://opensource.org/license/mit> und mehrere Handbuchseiten bei man7.org (`credentials(7)`, `inode(7)`, `chmod(1)`) konnten nicht abgerufen werden; ebenso mehrere Direktabrufe bei man7.org für Modul 8 (zunächst nicht freigegeben, später über Suchtreffer abgerufen) sowie die Ubuntu-Seite zu Firewalls unter <https://documentation.ubuntu.com/> (Weiterleitung) und ein älterer Artikel zu CIS-Härtung bei linux.com, auf den sich das Skript nicht stützt. Die zugehörigen Aussagen im Skript beruhen auf allgemeinem Fachwissen und sollten bei Bedarf an der Originalquelle geprüft werden.

## Weiterführend (nicht abgerufen)

- GNU-Projekt: Die vier Freiheiten freier Software und GNU General Public License, <https://www.gnu.org/licenses/>.

- Apache License 2.0, <https://www.apache.org/licenses/LICENSE-2.0>.

- Open Group: POSIX-Standard (Single UNIX Specification), <https://pubs.opengroup.org/onlinepubs/9799919799/>.

- Linux man-pages Projekt, <https://man7.org/linux/man-pages/>.

- LPI Learning Materials, <https://learning.lpi.org/>.

- Center for Internet Security: CIS Benchmarks, <https://www.cisecurity.org/cis-benchmarks> (nicht abgerufen).

- BSI: IT-Grundschutz, <https://www.bsi.bund.de/> (nicht abgerufen).

- Ansible-Projekt und HashiCorp: Originaldokumentation zu Ansible und Terraform, <https://docs.ansible.com/> und <https://developer.hashicorp.com/terraform> (nicht abgerufen; die Aussagen im Skript stützen sich auf die oben genannten Seiten).

- systemd-Projekt: `systemd.service(5)`, `systemd.unit(5)`, `journald.conf(5)` (nicht abgerufen; `Storage=auto` ist daher in Modul 8 nur als Hinweis genannt).

- ISO/IEC 27001 (Normtext kostenpflichtig, nicht abgerufen).
