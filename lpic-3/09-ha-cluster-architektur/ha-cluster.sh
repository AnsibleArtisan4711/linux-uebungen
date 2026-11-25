#!/usr/bin/env bash
# Modul 9: Hochverfügbarkeit: Corosync-Konfiguration, Pacemaker-CIB (crm_verify, crm_simulate), Quorum, Fencing-Prüfung, Ressourcen-Agenten. Es läuft kein Cluster (kein Corosync-Dienst); geprüft werden Dateien und Agenten. Alles unter /tmp/lpic3.
. "$(dirname "$0")/../lab.sh"
lab_up
trap 'ip netns del ha9 2>/dev/null; lab_down >/dev/null 2>&1' EXIT
export OCF_ROOT=/usr/lib/ocf
step "1. HA-Konzepte: Verfügbarkeit rechnen"
run "awk 'BEGIN {n=split(\"99 99.9 99.99 99.999\", v, \" \"); for (i=1;i<=n;i++) printf \"%s%% Verfügbarkeit = %.1f Minuten Ausfall im Jahr\\n\", v[i], (100-v[i])/100*365*24*60}'"
step "2. Cluster-Architektur: Bausteine und Werkzeuge"
run "command -v corosync pacemakerd pcs crm crm_mon crm_resource stonith_admin | sed 's|.*/||' | tr '\n' ' '; echo"
run "corosync -v | head -1; pacemakerd --version 2>&1 | head -1"
echo "# Laufzeit: Corosync (Mitgliedschaft, Nachrichten, Quorum) unter Pacemaker (Ressourcen-Verwaltung); Corosync nutzt UDP-Port 5405 (laut Fachwissen)"
step "3. Corosync: Konfiguration schreiben und prüfen"
cat > corosync.conf <<'CONF'
totem {
  version: 2
  cluster_name: lab
  transport: knet
}
nodelist {
  node {
    ring0_addr: 10.0.0.1
    name: node1
    nodeid: 1
  }
  node {
    ring0_addr: 10.0.0.2
    name: node2
    nodeid: 2
  }
}
quorum {
  provider: corosync_votequorum
  two_node: 1
}
logging {
  to_stderr: yes
}
CONF
echo "# Corosync prüft, ob die lokale Adresse zur Knotenliste passt: der Test läuft im Namensraum ha9 mit der Adresse 10.0.0.1 (node1)"
ip netns add ha9; ip -n ha9 link set lo up; ip -n ha9 addr add 10.0.0.1/32 dev lo
run "ip netns exec ha9 corosync -t -c corosync.conf 2>&1 | tail -1 | sed 's/^[A-Za-z]* [0-9]* [0-9:.]* //'; echo Rückgabewert \${PIPESTATUS[0]}"
run "corosync -t -c corosync.conf 2>&1 | grep -oE 'No valid name found for local host'"
run "corosync-keygen -k authkey 2>&1 | sed 's|$W/||'; wc -c < authkey | sed 's/^/Schlüssel in Byte: /'"
step "4. Pacemaker: Cluster-Informationsbasis (CIB) mit Ressourcen und Einschränkungen"
cat > cib.xml <<'XML'
<cib crm_feature_set="3.19.0" validate-with="pacemaker-3.9" epoch="1" num_updates="0" admin_epoch="0" have-quorum="1" dc-uuid="1">
  <configuration>
    <crm_config>
      <cluster_property_set id="cib-bootstrap-options">
        <nvpair id="o1" name="stonith-enabled" value="false"/>
        <nvpair id="o2" name="no-quorum-policy" value="stop"/>
      </cluster_property_set>
    </crm_config>
    <nodes>
      <node id="1" uname="node1"/>
      <node id="2" uname="node2"/>
    </nodes>
    <resources>
      <primitive id="vip" class="ocf" provider="heartbeat" type="IPaddr2">
        <instance_attributes id="vip-ia"><nvpair id="vip-ip" name="ip" value="192.0.2.100"/><nvpair id="vip-nm" name="cidr_netmask" value="24"/></instance_attributes>
        <operations><op id="vip-mon" name="monitor" interval="10s"/></operations>
      </primitive>
      <primitive id="web" class="ocf" provider="pacemaker" type="Dummy"/>
    </resources>
    <constraints>
      <rsc_colocation id="c1" rsc="web" with-rsc="vip" score="INFINITY"/>
      <rsc_order id="o-1" first="vip" then="web"/>
      <rsc_location id="l1" rsc="vip" node="node1" score="100"/>
    </constraints>
  </configuration>
  <status>
    <node_state id="1" uname="node1" in_ccm="true" crmd="online" join="member" expected="member" crm-debug-origin="x"/>
    <node_state id="2" uname="node2" in_ccm="true" crmd="online" join="member" expected="member" crm-debug-origin="x"/>
  </status>
</cib>
XML
run "crm_verify -x cib.xml; echo Rückgabewert \$?"
run "crm_simulate -x cib.xml -S 2>/dev/null | sed -n '/Transition Summary/,/^\$/p' | sed 's/ *\$//' | tr -s ' '"
run "crm_simulate -x cib.xml -s 2>&1 | grep 'allocation score' | sed 's/^pcmk__primitive_assign: //'"
step "5. Quorum: Mehrheit berechnen und Bedeutung von two_node"
run "awk 'BEGIN {for (n=2;n<=6;n++) printf \"%d Knoten: Quorum bei %d Stimmen, toleriert %d Ausfälle\\n\", n, int(n/2)+1, n-(int(n/2)+1)}'"
run "grep -E 'provider|two_node' corosync.conf | sed 's/^ *//'"
step "6. Fencing (STONITH): Pflicht in Produktionsclustern, hier Prüfung der Konfiguration"
run "stonith_admin -I 2>&1 | tail -3"
sed 's/name="stonith-enabled" value="false"/name="stonith-enabled" value="true"/' cib.xml > cib-stonith.xml
run "crm_verify -x cib-stonith.xml -V 2>&1 | grep -E 'error|Error' | head -2 | sed 's/^[a-z_]*: *//' | cut -c1-120; crm_verify -x cib-stonith.xml >/dev/null 2>&1; echo Rückgabewert \$?"
step "7. Ressourcen-Agenten: Dummy-Agent mit den OCF-Aufrufen und Rückgabewerten"
export OCF_RESOURCE_INSTANCE=d1 OCF_RESKEY_state=$W/dummy.state
A=$OCF_ROOT/resource.d/pacemaker/Dummy
for a in monitor start monitor stop monitor; do $A $a >/dev/null 2>&1; echo "Dummy $a: Rückgabewert $?"; done
run "OCF_ROOT=$OCF_ROOT $OCF_ROOT/resource.d/heartbeat/IPaddr2 meta-data | grep -oE '<parameter name=\"[a-z_]+\"' | cut -d'\"' -f2 | head -4 | tr '\n' ' '; echo"
run "ls $OCF_ROOT/resource.d | tr '\n' ' '; echo"
step "8. Fehlersuche im Cluster: Konfigurationsfehler vor dem Einspielen finden"
printf 'totem {\n version: 2\n nope: 1\n' > falsch.conf
run "corosync -t -c falsch.conf 2>&1 | tail -1 | sed 's/^parser error: //'"
sed 's/id="l1" rsc="vip"/id="l1" rsc="gibtsnicht"/' cib.xml > cib-falsch.xml
run "crm_verify -x cib-falsch.xml 2>&1 | head -2 | sed 's/^[a-z_]*: *//' | cut -c1-110; crm_verify -x cib-falsch.xml >/dev/null 2>&1; echo Rückgabewert \$?"
sed 's/type="Dummy"/type="Nichtda"/' cib.xml > cib-agent.xml
run "[ -x $OCF_ROOT/resource.d/pacemaker/Nichtda ] && echo vorhanden || echo 'Agent ocf:pacemaker:Nichtda existiert nicht'"
run "crm_verify -x cib-agent.xml 2>&1 | wc -l | sed 's/^/Meldungen von crm_verify bei unbekanntem Agenten: /'; crm_verify -x cib-agent.xml >/dev/null 2>&1; echo Rückgabewert \$?"
$OCF_ROOT/resource.d/pacemaker/Dummy bogus >/dev/null 2>&1; echo "\$ Dummy bogus: Rückgabewert $? (3 = nicht implementiert)"
