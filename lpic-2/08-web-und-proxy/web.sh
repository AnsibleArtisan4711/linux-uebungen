#!/usr/bin/env bash
# Modul 8: Apache (Virtual Hosts, HTTPS, Zugriff), Squid, Nginx (Reverse Proxy). Alle Dienste mit eigener Konfiguration auf Ports 8081-8085, nur im Sandkasten.
. "$(dirname "$0")/../lab.sh"
lab_up; chmod 755 $W
stopw() { for f in $W/apache.pid $W/nginx.pid $W/squid.pid; do [ -f $f ] && kill $(cat $f) 2>/dev/null; done; }
mkdir -p www/a www/b; echo "Seite A" > www/a/index.html; echo "Seite B" > www/b/index.html
step "1. Apache: eigene Konfiguration mit zwei Virtual Hosts"
M=/usr/lib/apache2/modules
cat > apache.conf <<CONF
ServerRoot "$W"
PidFile "$W/apache.pid"
Listen 127.0.0.1:8081
ErrorLog "$W/apache-error.log"
LogLevel warn
LoadModule mpm_prefork_module $M/mod_mpm_prefork.so
LoadModule authz_core_module $M/mod_authz_core.so
LoadModule authz_host_module $M/mod_authz_host.so
LoadModule authn_core_module $M/mod_authn_core.so
LoadModule authn_file_module $M/mod_authn_file.so
LoadModule auth_basic_module $M/mod_auth_basic.so
LoadModule authz_user_module $M/mod_authz_user.so
LoadModule dir_module $M/mod_dir.so
LoadModule mime_module $M/mod_mime.so
LoadModule alias_module $M/mod_alias.so
LoadModule socache_shmcb_module $M/mod_socache_shmcb.so
LoadModule ssl_module $M/mod_ssl.so
TypesConfig /etc/mime.types
User www-data
Group www-data
DefaultRuntimeDir "$W"
DocumentRoot "$W/www/a"
<Directory "$W/www">
  Require all granted
</Directory>
LogFormat "%v %>s %U" kurz
CustomLog "$W/apache-access.log" kurz
<VirtualHost 127.0.0.1:8081>
  ServerName a.lab.example
  DocumentRoot "$W/www/a"
</VirtualHost>
<VirtualHost 127.0.0.1:8081>
  ServerName b.lab.example
  DocumentRoot "$W/www/b"
  <Location /intern>
    AuthType Basic
    AuthName "Intern"
    AuthUserFile "$W/htpasswd"
    Require valid-user
  </Location>
  Alias /intern "$W/www/a"
</VirtualHost>
CONF
htpasswd -bc htpasswd ana Labor-Passwort >/dev/null 2>&1 || openssl passwd -apr1 Labor-Passwort | sed 's/^/ana:/' > htpasswd
run "apache2ctl -t -f $W/apache.conf 2>&1 | tail -1"
run "apache2ctl -S -f $W/apache.conf 2>&1 | grep -E 'namevhost' | sed 's/ (.*//'"
apache2 -f $W/apache.conf -k start 2>/dev/null; sleep 2
run "curl -s -H 'Host: a.lab.example' http://127.0.0.1:8081/"
run "curl -s -H 'Host: b.lab.example' http://127.0.0.1:8081/"
run "curl -s -o /dev/null -w '%{http_code}\\n' -H 'Host: b.lab.example' http://127.0.0.1:8081/intern/"
run "curl -s -o /dev/null -w '%{http_code}\\n' -u ana:Labor-Passwort -H 'Host: b.lab.example' http://127.0.0.1:8081/intern/"
run "curl -s -o /dev/null -w '%{http_code}\\n' -u ana:falsch -H 'Host: b.lab.example' http://127.0.0.1:8081/intern/"
run "cat apache-access.log | head -3"
kill $(cat apache.pid); sleep 1
step "2. Apache mit HTTPS: Zertifikat erzeugen und TLS prüfen"
openssl req -x509 -newkey rsa:2048 -nodes -keyout k.pem -out c.pem -days 30 -subj "/CN=a.lab.example" -addext "subjectAltName=DNS:a.lab.example" 2>/dev/null
sed -e 's/127.0.0.1:8081/127.0.0.1:8443/g' -e '/^<VirtualHost 127.0.0.1:8443>/,$d' apache.conf > apache-ssl.conf
cat >> apache-ssl.conf <<CONF
<VirtualHost 127.0.0.1:8443>
  ServerName a.lab.example
  DocumentRoot "$W/www/a"
  SSLEngine on
  SSLCertificateFile "$W/c.pem"
  SSLCertificateKeyFile "$W/k.pem"
  SSLProtocol -all +TLSv1.2 +TLSv1.3
</VirtualHost>
CONF
run "apache2ctl -t -f $W/apache-ssl.conf 2>&1 | tail -1"
apache2 -f $W/apache-ssl.conf -k start 2>/dev/null; sleep 2
run "curl -sk -H 'Host: a.lab.example' https://127.0.0.1:8443/"
run "curl -s -o /dev/null https://127.0.0.1:8443/; echo curl-Rückgabewert \$? '(60 = Zertifikat nicht vertrauenswürdig)'"
run "echo | openssl s_client -connect 127.0.0.1:8443 -servername a.lab.example 2>/dev/null | grep -E '^New,|subject='"
run "echo | openssl s_client -connect 127.0.0.1:8443 -tls1_2 2>/dev/null | grep -E '^New,'"
kill $(cat apache.pid); sleep 1
step "3. Squid: Zwischenspeicher-Proxy mit Zugriffsregeln"
chown proxy:proxy $W
cat > squid.conf <<CONF
http_port 127.0.0.1:8083
pid_filename $W/squid.pid
cache_dir ufs $W/squidcache 20 16 256
access_log $W/squid-access.log
cache_log $W/squid-cache.log
coredump_dir $W
acl sperre dstdomain .gesperrt.example
http_access deny sperre
http_access allow localhost
http_access deny all
CONF
run "squid -k parse -f $W/squid.conf 2>&1 | grep -E 'ERROR|FATAL' | head -2; echo parse beendet"
run "squid -z -f $W/squid.conf 2>&1 | grep -c 'Making directories' | sed 's/^/angelegte Cache-Verzeichnisse (Ausgabezeilen): /'"
squid -f $W/squid.conf 2>/dev/null; sleep 3
(cd www/a && python3 -m http.server 8082 --bind 127.0.0.1 >/dev/null 2>&1 &); sleep 1
run "curl -s --noproxy '' -x http://127.0.0.1:8083 http://127.0.0.1:8082/"
run "curl -s -o /dev/null -w '%{http_code}\\n' -x http://127.0.0.1:8083 http://test.gesperrt.example/"
squid -f $W/squid.conf -k shutdown 2>/dev/null; sleep 3
run "grep -oE 'TCP_[A-Z_]+/[0-9]+' squid-access.log | sort | uniq -c"
step "4. Nginx: Webserver und Reverse Proxy"
cat > nginx.conf <<CONF
pid $W/nginx.pid;
error_log $W/nginx-error.log;
events {}
http {
  access_log $W/nginx-access.log;
  upstream app { server 127.0.0.1:8082; }
  server {
    listen 127.0.0.1:8084;
    root $W/www/b;
    location /proxy/ { proxy_pass http://app/; proxy_set_header X-Forwarded-For \$remote_addr; }
  }
}
CONF
run "nginx -t -c $W/nginx.conf 2>&1 | sed 's|$W/||'"
nginx -c $W/nginx.conf 2>/dev/null; sleep 1
run "curl -s http://127.0.0.1:8084/"
run "curl -s http://127.0.0.1:8084/proxy/"
run "curl -sI http://127.0.0.1:8084/ | grep -E '^(HTTP|Server)' | sed 's/[0-9.]*\\r\\?\$//'"
kill $(cat nginx.pid) 2>/dev/null
step "5. Fehlersuche: Syntaxfehler und belegter Port"
printf 'Listen 127.0.0.1:8081\nFalscheDirektive an\n' > kaputt.conf
run "apache2ctl -t -f $W/kaputt.conf 2>&1 | head -1 | sed 's|$W/||'"
printf 'events {}\nhttp { server { listen 127.0.0.1:8082 } }\n' > nginx2.conf
run "nginx -t -c $W/nginx2.conf 2>&1 | head -1 | sed 's|$W/||'"
(cd www/a && python3 -m http.server 8090 --bind 127.0.0.1 >/dev/null 2>&1 &); sleep 1
printf 'pid %s/n2.pid;\nerror_log %s/n2.log;\nevents {}\nhttp { server { listen 127.0.0.1:8090; } }\n' $W $W > nginx3.conf
run "nginx -c $W/nginx3.conf 2>&1 | head -1 | sed 's|$W/||'"
pkill -f 'http.server 8082' 2>/dev/null; pkill -f 'http.server 8090' 2>/dev/null; stopw
