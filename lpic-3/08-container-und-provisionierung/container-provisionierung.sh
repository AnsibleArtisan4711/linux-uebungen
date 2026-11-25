#!/usr/bin/env bash
# Modul 8: Container (Namensräume von Hand, Buildah und Podman mit vfs-Speicher, OCI-Abbilder) und Provisionierung (cloud-init-Schema, Ansible lokal). Docker hat im Labor keinen Dienst. Alles unter /tmp/lpic3.
. "$(dirname "$0")/../lab.sh"
lab_up
bd() { buildah --root $W/st --runroot $W/sr --storage-driver vfs "$@"; }
pd() { podman --root $W/st --runroot $W/sr --storage-driver vfs --cgroup-manager=cgroupfs --events-backend=file "$@"; }
export -f bd pd
trap 'pd rm -af >/dev/null 2>&1; lab_down >/dev/null 2>&1' EXIT
step "1. Container-Konzepte: Namensräume und Isolation von Hand"
run "ls /proc/self/ns | tr '\n' ' '; echo"
run "unshare --uts --pid --fork --mount-proc bash -c 'hostname lpic3-isoliert; hostname; ps -e | wc -l | sed \"s/^/Prozesse im neuen PID-Namensraum: /\"'"
run "hostname | sed 's/.*/Rechnername außerhalb bleibt unverändert: ja/'"
run "unshare --net bash -c 'ip -br link | awk \"{print \\\$1}\" | tr \"\\n\" \" \"; echo'"
step "2. LXC: nicht installiert; ein einfacher Container aus Wurzelverzeichnis, chroot und Namensräumen"
run "command -v lxc-create lxc-start lxc-ls >/dev/null && echo vorhanden || echo 'LXC nicht installiert: nicht ausgeführt'"
mkdir -p rootfs/bin rootfs/proc; cp /usr/bin/busybox rootfs/bin/busybox
run "unshare --uts --pid --fork --mount --net chroot rootfs /bin/busybox sh -c 'busybox mount -t proc proc /proc; busybox hostname lxc-aehnlich; busybox hostname; busybox ps | wc -l | busybox sed \"s/^/Prozesse: /\"; busybox ls /bin | busybox head -1'"
step "3. Docker: Client vorhanden, Dienst fehlt; Abbild stattdessen mit Buildah und Containerfile bauen"
run "docker --version | cut -d, -f1"
run "docker info 2>&1 | grep -E 'ERROR|Cannot connect' | head -1 | cut -c1-90"
cat > Containerfile <<'CF'
FROM scratch
COPY busybox /bin/busybox
LABEL maintainer="lab"
ENTRYPOINT ["/bin/busybox", "echo", "Hallo aus dem Container"]
CF
cp /usr/bin/busybox busybox
run "bd bud -q -t lab/hallo:1 -f Containerfile . 2>&1 | tail -1 | cut -c1-12 | sed 's/.*/Abbild gebaut (Kennung gekürzt)/'"
run "pd images --format '{{.Repository}} {{.Tag}}'"
run "pd run --rm --network=none localhost/lab/hallo:1"
run "pd run --rm --network=none --entrypoint /bin/busybox localhost/lab/hallo:1 uname -s"
step "4. OCI und Abbilder: Metadaten, Schichten, Export"
run "pd image inspect localhost/lab/hallo:1 --format '{{.Architecture}} {{.Os}} Schichten={{len .RootFS.Layers}}'"
run "pd save --format oci-archive -o hallo.tar localhost/lab/hallo:1 2>/dev/null && tar tf hallo.tar | grep -E 'index.json|oci-layout|blobs/sha256/' | sed 's|blobs/sha256/.*|blobs/sha256/<Hash>|' | sort -u | tr '\n' ' '; echo"
run "skopeo inspect oci-archive:hallo.tar | grep -E '\"(Architecture|Os)\"' | tr -d ' ,' | tr '\n' ' '; echo"
run "skopeo copy oci-archive:hallo.tar oci:ocidir:1 2>&1 | tail -1 | cut -c1-30; ls ocidir | tr '\n' ' '; echo"
step "5. Container-Netzwerk und -Speicher: Netzwerk none, Volume per Bind-Mount"
mkdir daten; echo "Inhalt auf dem Host" > daten/info.txt
run "pd run --rm --network=none -v $W/daten:/daten:ro --entrypoint /bin/busybox localhost/lab/hallo:1 cat /daten/info.txt"
run "pd run --rm --network=none -v $W/daten:/daten:ro --entrypoint /bin/busybox localhost/lab/hallo:1 touch /daten/neu 2>&1 | tail -1 | cut -c1-70"
run "pd run --rm --network=none --entrypoint /bin/busybox localhost/lab/hallo:1 ip -o link 2>&1 | awk '{print \$2}' | tr '\n' ' '; echo"
step "6. Orchestrierung: Konzepte (Pod-Beschreibung als YAML prüfen, kein Cluster)"
cat > pod.yaml <<'YAML'
apiVersion: v1
kind: Pod
metadata:
  name: lab-pod
spec:
  containers:
    - name: web
      image: localhost/lab/hallo:1
      resources:
        limits: { memory: "64Mi", cpu: "250m" }
YAML
run "python3 -c \"import yaml; d=yaml.safe_load(open('pod.yaml')); print(d['kind'], d['metadata']['name'], d['spec']['containers'][0]['image'])\""
run "command -v kubectl kubeadm >/dev/null && echo vorhanden || echo 'kubectl nicht installiert: Cluster nicht ausgeführt'"
step "7. Provisionierung: cloud-init-Schema und Ansible lokal"
cat > user-data <<'UD'
#cloud-config
hostname: lab-vm
users:
  - name: ana
    groups: [sudo]
    shell: /bin/bash
packages:
  - htop
runcmd:
  - echo bereit > /var/tmp/cloud-init-ok
UD
run "cloud-init schema -c user-data 2>&1 | tail -1"
cat > pb.yml <<'PB'
- hosts: localhost
  connection: local
  gather_facts: false
  tasks:
    - name: Verzeichnis anlegen
      ansible.builtin.file: { path: /tmp/lpic3/bereit, state: directory, mode: "0750" }
    - name: Konfiguration schreiben
      ansible.builtin.copy: { dest: /tmp/lpic3/bereit/app.conf, content: "port=8080\n", mode: "0640" }
PB
run "ansible-playbook --syntax-check pb.yml 2>&1 | tail -1"
run "ANSIBLE_LOCALHOST_WARNING=False ANSIBLE_INVENTORY_UNPARSED_WARNING=False ansible-playbook pb.yml 2>&1 | grep -E '^localhost|^PLAY RECAP' | sed 's/ *: / : /' | tr -s ' '"
run "ANSIBLE_LOCALHOST_WARNING=False ANSIBLE_INVENTORY_UNPARSED_WARNING=False ansible-playbook pb.yml 2>&1 | grep -E '^localhost' | tr -s ' '"
step "8. Fehlersuche: Abbildname, Containerfile, Aufruf, Schema, Playbook"
run "pd run --rm localhost/lab/gibtsnicht:1 2>&1 | tail -1 | cut -c1-80"
printf 'FROM scratch\nCOPY nichtda /x\n' > falsch.cf
run "bd bud -q -f falsch.cf . 2>&1 | tail -1 | cut -c1-90"
run "pd run --rm --network=none --entrypoint /bin/gibtsnicht localhost/lab/hallo:1 2>&1 | tail -1 | cut -c1-100"
printf '#cloud-config\nusers: 5\n' > user-falsch
run "cloud-init schema -c user-falsch 2>&1 | grep -iE 'error|invalid|not of type' | head -1 | cut -c1-100"
printf -- '- hosts: localhost\n  tasks:\n    - name: x\n      ansible.builtin.gibtsnicht: {}\n' > pb-falsch.yml
run "ansible-playbook --syntax-check pb-falsch.yml 2>&1 | grep -E 'ERROR|couldn' | head -1 | cut -c1-110"
