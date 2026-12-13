#!/usr/bin/bash
set -eu
fedora=$(rpm -E %fedora)
function f { dnf --{assumeyes,nodocs,setopt=install_weak_deps=0} $@; }
echo "Using ID $1 for cloud user and group."
echo "This is Fedora $fedora."
f install systemd caddy fcgi jq iproute bind-utils \
php{,-{cli,bcmath,gmp,fpm,xml,process,gd,mbstring,intl,opcache,json,zip,pgsql,sodium,redis,pecl-{apcu,imagick}}}
f clean all
echo u cloud $1 | systemd-sysusers -
rm /etc/php-fpm.d/*
cd /tmp
mv php/fpm.ini /etc/php-fpm.d/cloud.conf
mv php/php.ini /etc/php.d/99-nextcloud.ini
mv Caddyfile /etc/caddy/Caddyfile
mkdir -p /etc/systemd/system/caddy.service.d
mv caddy-state.conf /etc/systemd/system/caddy.service.d/state.conf
new_units=$(ls units/)
mv units/* /etc/systemd/system/
mv alive.sh cloud-init.sh /usr/local/bin/
# Kept out of the Nextcloud tree, where core's integrity check rejects extra files
mv apps.txt /usr/local/share/nextcloud-apps.txt
chmod o+x /usr/local/bin/*
rm -r *
systemctl set-default container.target
systemctl enable $new_units caddy.service
