#!/usr/bin/bash
set -eu
fedora=$(rpm -E %fedora)
function f { microdnf --{assumeyes,nodocs,setopt=install_weak_deps=0} $@; }
echo "Using ID $1 for freshrss user and group."
echo "This is Fedora $fedora."
mv /srv/* /srv/FreshRSS
ls -l /srv/
f install httpd mod_auth_openidc mailcap systemd \
php{,-{cli,gmp,fpm,xml,mbstring,intl,opcache,zip,sqlite3,pecl-apcu}}
f clean all
echo u freshrss $1 | systemd-sysusers -
chown -R freshrss:apache /srv/FreshRSS
rm /etc/php-fpm.d/*
rm /etc/httpd/conf.d/*.conf
mv /tmp/httpd.conf /etc/httpd/conf/httpd.conf
cd /tmp
mv php/fpm.ini /etc/php-fpm.d/freshrss.conf
mv php/php.ini /etc/php.d/99-freshrss.ini
rm --verbose /etc/php.d/*-{calendar,exif,ftp}.ini
# The site config is FreshRSS's own Apache file, so the OIDC protection of /i/ tracks upstream.
# Apache cannot open /dev/stderr when systemd runs it, so errors go to the journal through syslog.
sed -e 's#/var/www/FreshRSS#/srv/FreshRSS#g' -e 's#^ErrorLog /dev/stderr#ErrorLog syslog:daemon#' /srv/FreshRSS/Docker/FreshRSS.Apache.conf > /etc/httpd/conf.d/freshrss.conf
cat >> /etc/httpd/conf.d/freshrss.conf <<'CONF'
<FilesMatch "\.php$">
	SetHandler "proxy:unix:/run/php-fpm/freshrss.sock|fcgi://localhost"
</FilesMatch>
SetEnv HTTPS on
Alias /alive /srv/FreshRSS/p/favicon.ico
CONF
mkdir -p /etc/systemd/system/httpd.service.d
mv httpd-oidc.conf /etc/systemd/system/httpd.service.d/oidc.conf
new_units=$(ls units/)
mv units/* /etc/systemd/system/
rm -r *
systemctl set-default container.target
systemctl enable $new_units
