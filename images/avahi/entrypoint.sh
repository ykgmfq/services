#!/bin/sh
# The container uses host networking, so avahi would otherwise announce on every
# Podman bridge as well as the LAN. Restrict it to the interface that carries the
# default route, which keeps the config independent of the NIC's name.
#
# The rootfs is read-only, so the adjusted config is written to the /run tmpfs.
set -e

iface=$(awk '$2 == "00000000" { print $1; exit }' /proc/net/route)
config=/run/avahi-daemon.conf

if [ -n "$iface" ]; then
	echo "Restricting avahi to interface $iface."
	sed "s|#allow-interfaces=.*|allow-interfaces=$iface|" /etc/avahi/avahi-daemon.conf > "$config"
else
	echo "No default route found, so avahi will use all interfaces."
	cp /etc/avahi/avahi-daemon.conf "$config"
fi

exec avahi-daemon --file="$config"
