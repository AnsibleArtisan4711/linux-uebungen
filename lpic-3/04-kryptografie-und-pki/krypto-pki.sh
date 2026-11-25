#!/usr/bin/env bash
# Modul 4: Kryptografie und PKI: eigene Zertifizierungsstellen mit OpenSSL, TLS-Test, GnuPG, verschlüsseltes Abbild, TLSA-Daten. Alles unter /tmp/lpic3.
. "$(dirname "$0")/../lab.sh"
lab_up; export GNUPGHOME=$W/gnupg; mkdir -m 700 $GNUPGHOME
trap 'pkill -f "openssl s_server" 2>/dev/null; gpgconf --kill all 2>/dev/null; lab_down >/dev/null 2>&1' EXIT
step "1. X.509 und PKI: Wurzel-CA und Zwischen-CA anlegen"
mkdir -p ca/root ca/inter ca/out; : > ca/root/index.txt; : > ca/inter/index.txt; echo 1000 > ca/root/serial; echo 1000 > ca/inter/serial; echo 1000 > ca/inter/crlnumber
cat > ca.cnf <<'CONF'
[ca]
default_ca = CA_default
[CA_default]
dir = .
database = $dir/index.txt
new_certs_dir = $dir
serial = $dir/serial
crlnumber = $dir/crlnumber
default_md = sha256
default_days = 365
default_crl_days = 30
policy = pol
copy_extensions = copy
unique_subject = no
[pol]
commonName = supplied
[req]
distinguished_name = dn
prompt = no
[dn]
CN = x
[v3_ca]
basicConstraints = critical, CA:TRUE
keyUsage = critical, keyCertSign, cRLSign
subjectKeyIdentifier = hash
[v3_inter]
basicConstraints = critical, CA:TRUE, pathlen:0
keyUsage = critical, keyCertSign, cRLSign
subjectKeyIdentifier = hash
[v3_server]
basicConstraints = CA:FALSE
keyUsage = critical, digitalSignature, keyEncipherment
extendedKeyUsage = serverAuth
subjectAltName = DNS:www.lab.example, IP:127.0.0.1
CONF
run "openssl req -x509 -newkey rsa:2048 -nodes -keyout ca/root/key.pem -out ca/root/cert.pem -days 3650 -subj '/CN=Lab Root CA' -config ca.cnf -extensions v3_ca 2>&1 | tail -1; echo Rückgabewert \${PIPESTATUS[0]}"
run "openssl req -newkey rsa:2048 -nodes -keyout ca/inter/key.pem -out ca/inter/req.pem -subj '/CN=Lab Issuing CA' 2>&1 | tail -1; echo Rückgabewert \${PIPESTATUS[0]}"
run "(cd ca/root && openssl ca -batch -config ../../ca.cnf -name CA_default -keyfile key.pem -cert cert.pem -in ../inter/req.pem -out ../inter/cert.pem -extensions v3_inter -days 1825 -notext 2>&1 | grep -E 'Certificate is to be|Write out|Data Base Updated' | head -3)"
step "2. OpenSSL-CA im Betrieb: Serverzertifikat ausstellen, Kette prüfen, widerrufen, Sperrliste"
run "openssl req -newkey rsa:2048 -nodes -keyout ca/out/server.key -out ca/out/server.csr -subj '/CN=www.lab.example' -addext 'subjectAltName=DNS:www.lab.example,IP:127.0.0.1' 2>&1 | tail -1; echo Rückgabewert \${PIPESTATUS[0]}"
run "(cd ca/inter && openssl ca -batch -config ../../ca.cnf -keyfile key.pem -cert cert.pem -in ../out/server.csr -out ../out/server.pem -extensions v3_server -notext 2>&1 | grep -E 'Write out database')"
cat ca/inter/cert.pem ca/root/cert.pem > ca/out/kette.pem
run "openssl verify -CAfile ca/root/cert.pem -untrusted ca/inter/cert.pem ca/out/server.pem | sed 's|ca/out/||'"
run "openssl x509 -in ca/out/server.pem -noout -subject -issuer -ext subjectAltName,keyUsage,extendedKeyUsage | sed 's/^ *//'"
run "openssl x509 -in ca/out/server.pem -noout -dates | cut -d= -f1 | tr '\n' ' '; echo; openssl x509 -in ca/out/server.pem -noout -fingerprint -sha256 | cut -d= -f1"
run "(cd ca/inter && openssl ca -batch -config ../../ca.cnf -keyfile key.pem -cert cert.pem -revoke ../out/server.pem 2>&1 | grep -E 'Revoking|Data Base' | head -2)"
run "(cd ca/inter && openssl ca -batch -config ../../ca.cnf -keyfile key.pem -cert cert.pem -gencrl -out crl.pem 2>&1 | tail -1); openssl crl -in ca/inter/crl.pem -noout -issuer | sed 's/^issuer=//'; openssl crl -in ca/inter/crl.pem -noout -text | grep -c 'Serial Number' | sed 's/^/gesperrte Seriennummern: /'"
run "openssl verify -crl_check -CAfile ca/out/kette.pem -CRLfile ca/inter/crl.pem ca/out/server.pem 2>&1 | grep -E 'error|OK' | head -1 | sed 's|ca/out/||'"
step "3. TLS für Dienste: Test mit s_server und s_client"
openssl req -newkey rsa:2048 -nodes -keyout ca/out/s2.key -out ca/out/s2.csr -subj '/CN=www.lab.example' -addext 'subjectAltName=DNS:www.lab.example,IP:127.0.0.1' >/dev/null 2>&1
(cd ca/inter && openssl ca -batch -config ../../ca.cnf -keyfile key.pem -cert cert.pem -in ../out/s2.csr -out ../out/s2.pem -extensions v3_server -notext >/dev/null 2>&1)
cat ca/out/s2.pem ca/inter/cert.pem > ca/out/s2-voll.pem
(openssl s_server -accept 8443 -cert ca/out/s2.pem -cert_chain ca/inter/cert.pem -key ca/out/s2.key -www -tls1_3 >s_server.log 2>&1 &); sleep 1
run "echo | openssl s_client -connect 127.0.0.1:8443 -servername www.lab.example -verify_hostname www.lab.example -CAfile ca/root/cert.pem 2>&1 | grep -E 'Verification|Verify return code|^New,' | head -3"
run "echo | openssl s_client -connect 127.0.0.1:8443 -verify_hostname falsch.lab.example -CAfile ca/root/cert.pem 2>&1 | grep -E 'Verify return code|Verification' | head -2"
run "echo | openssl s_client -connect 127.0.0.1:8443 2>&1 | grep -E '^New,'; echo | openssl s_client -connect 127.0.0.1:8443 -tls1_2 2>&1 | grep -oE 'alert protocol version|handshake failure|no protocols available' | head -1"
pkill -f "openssl s_server"
step "4. GnuPG: Schlüssel erzeugen, signieren, verschlüsseln"
run "gpg --batch --pinentry-mode loopback --passphrase '' --quick-generate-key 'Ana Labor <ana@lab.example>' ed25519 sign 1y 2>&1 | tail -1 | cut -c1-40"
run "gpg --list-keys --with-colons 2>/dev/null | awk -F: '/^pub/ {print \"Algorithmus-Nr:\", \$4, \"Länge:\", \$3}'"
echo "geheime Nachricht" > nachricht.txt
run "gpg --batch --yes --pinentry-mode loopback --passphrase '' --quick-add-key \$(gpg --list-keys --with-colons | awk -F: '/^fpr/ {print \$10; exit}') cv25519 encr 1y 2>&1 | tail -1 | cut -c1-30"
run "gpg --batch --yes -a --detach-sign --pinentry-mode loopback --passphrase '' nachricht.txt 2>&1 | tail -1; gpg --verify nachricht.txt.asc nachricht.txt 2>&1 | grep -E 'Good signature' | sed 's/^gpg: //'"
run "gpg --batch --yes -r ana@lab.example --trust-model always -e nachricht.txt 2>&1 | tail -1; ls nachricht.txt.gpg | sed 's/^/Datei: /'; gpg --batch --pinentry-mode loopback --passphrase '' -d nachricht.txt.gpg 2>/dev/null"
step "5. Verschlüsselte Dateisysteme: LUKS auf einer Datei"
truncate -s 32M luks.img
run "echo -n Labor-Phrase | cryptsetup luksFormat --batch-mode --type luks2 --pbkdf pbkdf2 --pbkdf-force-iterations 1000 luks.img - 2>&1 | tail -1; echo Rückgabewert \${PIPESTATUS[1]}"
run "cryptsetup luksDump luks.img 2>&1 | grep -E '^Version|cipher:|^Keyslots:' | head -3 | tr -s ' \\t' ' ' | sed 's/^ //'"
run "echo -n Labor-Phrase | cryptsetup open luks.img lpic3crypt - 2>&1 | head -2 | cut -c1-90"
step "6. DNS und Kryptografie: TLSA-Datensatz (DANE) aus dem Zertifikat berechnen"
run "openssl x509 -in ca/out/s2.pem -noout -pubkey | openssl pkey -pubin -outform DER | openssl dgst -sha256 -binary | od -An -tx1 | tr -d ' \\n' | awk '{print \"_443._tcp.www.lab.example. IN TLSA 3 1 1\", length(\$1), \"Hex-Zeichen (SHA-256)\"}'"
run "dnssec-keygen -a ECDSAP256SHA256 -n ZONE lab.example 2>/dev/null | sed -E 's/\+013\+[0-9]+/+013+<Nummer>/'; ls Klab* | wc -l | sed 's/^/Dateien: /'"
step "7. ACME und Automatisierung (nicht ausgeführt)"
run "command -v certbot acme.sh lego step || echo 'kein ACME-Client installiert und kein Internetzugang für eine Zertifizierungsstelle: nicht ausgeführt'"
echo '# Ablauf laut Fachwissen: Konto anlegen, Domäne beweisen (HTTP-01 oder DNS-01), Zertifikat abholen, per Zeitplan erneuern'
step "8. Fehlersuche: Ablauf, falsche Kette, falscher Host"
run "openssl verify -CAfile ca/root/cert.pem ca/out/s2.pem 2>&1 | grep -E 'error|OK' | head -1 | sed 's|ca/out/||'"
run "openssl x509 -in ca/out/s2.pem -noout -checkend 0 && echo 'Zertifikat ist noch gültig'; openssl x509 -in ca/out/s2.pem -noout -checkend 99999999 || true"
run "openssl x509 -in ca/out/s2.pem -noout -checkhost falsch.lab.example; openssl x509 -in ca/out/s2.pem -noout -checkhost www.lab.example"
run "openssl x509 -in ca/out/s2.pem -noout -modulus | md5sum | cut -c1-8; openssl rsa -in ca/out/s2.key -noout -modulus | md5sum | cut -c1-8"
