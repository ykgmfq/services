#!/bin/sh
# Each `<user>=<password>` line in the secret defines one Samba user.
# The matching Unix account with its fixed uid is created at build time in install.sh.
set -e
install -d -m 0755 /run/samba/private /run/samba/state /run/samba/cache /run/samba/lock

while IFS='=' read -r user password; do
	case "$user" in
		''|'#'*) continue ;;
	esac
	printf '%s\n%s\n' "$password" "$password" | smbpasswd -s -a "$user"
done < /run/secrets/samba_passwords

exec smbd --foreground --no-process-group --debug-stdout
