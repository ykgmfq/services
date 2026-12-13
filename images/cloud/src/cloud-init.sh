#!/usr/bin/bash
set -euo pipefail
cd /usr/share/nextcloud
until php occ status >/dev/null 2>&1; do
	sleep 2
done
# occ upgrade exits 3 when the schema is already current
php occ upgrade || test $? -eq 3
# Baking only stages an app's code; app:enable is idempotent, so run it unconditionally here.
xargs -a /usr/local/share/nextcloud-apps.txt -I{} php occ app:enable {}
# The document server fetches files by container name, so that name has to be trusted.
php occ config:system:set trusted_domains 3 --value=cloud-pod
# The push daemon calls Nextcloud from loopback and must be a trusted proxy; setup's self-test needs the running daemon, so only the endpoint is set here.
php occ config:system:set trusted_proxies 1 --value=127.0.0.1
# The endpoint is the public URL that clients connect to.
# The pod itself only uses it in the push self-test, which needs the public name to be reachable from inside the pod.
php occ config:app:set notify_push base_endpoint --value=https://cloud.dm-poepperl.de/push
# Only the browser uses the public host, to load the editor.
# The two servers reach each other by container name over the shared bridge network.
php occ config:app:set eurooffice DocumentServerUrl --value=https://office.dm-poepperl.de/
php occ config:app:set eurooffice DocumentServerInternalUrl --value=http://office/
php occ config:app:set eurooffice StorageUrl --value=http://cloud-pod/
php occ config:app:set eurooffice jwt_header --value=AuthorizationJwt
php occ config:app:set eurooffice jwt_secret --value="$OFFICE_JWT_SECRET" >/dev/null
# Authelia's public name resolves to ingress on a private address, which Nextcloud refuses to contact unless local servers are allowed.
php occ config:system:set allow_local_remote_servers --value=true --type=boolean
# The unhashed login becomes the Nextcloud user id, so existing accounts are matched by name.
oidc_args=(--clientid=nextcloud "--clientsecret=$OIDC_CLIENT_SECRET")
oidc_args+=(--discoveryuri=https://auth.dm-poepperl.de/.well-known/openid-configuration)
oidc_args+=("--scope=openid email profile groups" --unique-uid=0 --mapping-uid=preferred_username)
oidc_args+=(--mapping-email=email --mapping-display-name=name)
php occ user_oidc:provider authelia "${oidc_args[@]}" >/dev/null
# With a single provider and no other backends allowed, the login page redirects straight to Authelia instead of showing the password form.
php occ config:app:set user_oidc allow_multiple_user_backends --value=0 --type=integer
php occ maintenance:mode --off
