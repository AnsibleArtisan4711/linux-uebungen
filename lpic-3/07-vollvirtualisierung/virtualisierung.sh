#!/usr/bin/env bash
# Modul 7: Vollvirtualisierung: Konzepte, Xen- und KVM-Voraussetzungen, libvirt (Testtreiber test:///default), Abbilder mit qemu-img, VM-Netzwerk mit Bridge und TAP. Es wird keine VM gestartet (kein /dev/kvm, kein qemu-system). Alles unter /tmp/lpic3.
. "$(dirname "$0")/../lab.sh"
lab_up
vsh() { printf '%s\n' "$@" | virsh -c test:///default 2>&1 | grep -v -E '^(Welcome to virsh|Type:|       |$)' | sed 's/^virsh # /> /'; }
export -f vsh
trap 'ip link del br7 2>/dev/null; ip tuntap del dev tap7 mode tap 2>/dev/null; lab_down >/dev/null 2>&1' EXIT
step "1. Virtualisierungskonzepte: Was bietet dieses System?"
run "grep -cE 'vmx|svm' /proc/cpuinfo | sed 's|^|Zeilen mit vmx oder svm in /proc/cpuinfo: |'"
run "lscpu | grep -E '^Hypervisor vendor' | tr -s ' '; systemd-detect-virt"
run "ls /dev/kvm 2>&1 | sed 's/^ls: cannot access/ls: kein Zugriff auf/'"
step "2. Xen: Werkzeuge und Beispielkonfiguration (Xen-Hypervisor und xl sind nicht installiert)"
run "command -v xl xenstore-ls >/dev/null && echo vorhanden || echo 'xl nicht installiert: nicht ausgeführt'; ls /proc/xen 2>&1 | sed 's/^ls: cannot access/ls: kein Zugriff auf/'"
cat > domu.cfg <<'CFG'
name = "lab-domu"
type = "pvh"
memory = 256
vcpus = 1
disk = [ 'format=qcow2,vdev=xvda,access=rw,target=/var/lib/xen/lab-domu.qcow2' ]
vif = [ 'bridge=xenbr0' ]
CFG
run "cut -d= -f1 domu.cfg | tr -d ' ' | tr '\n' ' '; echo"
step "3. KVM und QEMU: Voraussetzungen und Befehlszeile (QEMU-Systememulation ist nicht installiert)"
run "command -v qemu-system-x86_64 qemu-img qemu-nbd | sed 's|.*/||' | tr '\n' ' '; echo"
echo "# nicht ausgeführt (Beispielbefehl): qemu-system-x86_64 -enable-kvm -m 256 -smp 1 -drive file=lab1.qcow2,if=virtio -nic bridge,br=br0,model=virtio-net-pci -nographic"
run "qemu-img --version | head -1 | cut -d' ' -f1-3"
step "4. libvirt: Verbindung, Domänen und Netzwerke (Testtreiber, keine echte VM)"
cat > lab1.xml <<'XML'
<domain type='test'>
  <name>lab1</name>
  <memory unit='MiB'>256</memory>
  <vcpu>1</vcpu>
  <os><type arch='x86_64'>hvm</type></os>
  <devices>
    <disk type='file' device='disk'><driver name='qemu' type='qcow2'/><source file='/tmp/lpic3/lab1.qcow2'/><target dev='vda' bus='virtio'/></disk>
    <interface type='network'><source network='default'/><model type='virtio'/></interface>
  </devices>
</domain>
XML
run "virsh --version; virsh -c test:///default uri"
run "virsh -c test:///default list --all | tail -n +3 | awk 'NF {print \$2, \$3}'"
run "virsh -c test:///default net-list --all | tail -n +3 | awk 'NF {print \$1, \$2}'"
run "virt-xml-validate lab1.xml domain 2>&1 | tail -1"
step "5. VM-Abbilder: qcow2, Overlay, Konvertierung, Prüfung, Größe ändern"
run "qemu-img create -f qcow2 basis.qcow2 64M 2>&1 | sed 's/lazy_refcounts=off //; s/refcount_bits=16//' | cut -c1-70"
run "qemu-img create -f qcow2 -b basis.qcow2 -F qcow2 overlay.qcow2 2>&1 | cut -c1-70"
run "qemu-img info overlay.qcow2 | grep -E '^(file format|virtual size|backing file:)' | sed 's|/tmp/lpic3/||'"
run "qemu-img convert -f qcow2 -O raw basis.qcow2 basis.raw && qemu-img info basis.raw | grep -E '^(file format|virtual size)'"
run "qemu-img resize basis.qcow2 +64M 2>&1; qemu-img info basis.qcow2 | grep 'virtual size'"
run "qemu-img snapshot -c vor-update basis.qcow2; qemu-img snapshot -l basis.qcow2 | awk 'NR>2 {print \$2}'"
run "qemu-img check basis.qcow2 2>&1 | head -1"
run "du -k --apparent-size basis.raw | cut -f1 | sed 's/^/Rohabbild scheinbar (KiB): /'; du -k basis.raw | cut -f1 | sed 's/^/Rohabbild belegt (KiB): /'"
step "6. VM-Netzwerk: Bridge und TAP-Gerät (TAP wäre der Anschluss einer VM)"
run "ip link add br7 type bridge && ip tuntap add dev tap7 mode tap && ip link set tap7 master br7 && ip -d link show tap7 | grep -oE 'tun type tap|master br7' | tr '\n' ' '; echo"
run "bridge link show | grep -oE 'tap7|master br7' | tr '\n' ' '; echo"
run "virsh -c test:///default net-dumpxml default | grep -oE '<(bridge name|ip address)=[^/>]*' | tr '\n' ' '; echo"
step "7. VM-Verwaltung: Lebenszyklus mit virsh (Testtreiber)"
run "vsh 'define lab1.xml' 'start lab1' 'suspend lab1' 'domstate lab1' 'resume lab1' 'autostart lab1' 'domstate lab1' 'destroy lab1' 'undefine lab1' | grep -E \"^(Domain|paused|running|shut off)\""
step "8. Fehlersuche: ungültige Definition, fehlendes Backing File, kein libvirt-Dienst, beschädigtes Abbild"
printf '<domain type="test"><name>kaputt</name><memory>abc</memory></domain>\n' > kaputt.xml
run "vsh 'define kaputt.xml' | grep -E 'error' | head -2 | cut -c1-100"
run "virt-xml-validate kaputt.xml domain 2>&1 | tail -1 | cut -c1-70"
run "rm basis.qcow2; qemu-img check overlay.qcow2 2>&1 | head -1 | cut -c1-100 | sed 's|/tmp/lpic3/||g'"
run "virsh -c qemu:///system list 2>&1 | head -1 | cut -c1-100"
printf 'kein qcow2' > kaputt.qcow2
run "qemu-img info kaputt.qcow2 2>&1 | grep -E 'file format' "
