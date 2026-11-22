#!/usr/bin/fish
function abort
    buildah rm $argv
    exit 1
end
set tag (basename (pwd))
set alpine 3
set ctr (buildah from --pull docker.io/library/alpine:$alpine)
set install (cat install.sh | string collect)
and buildah run $ctr sh -c $install
and buildah copy $ctr samba.service /etc/avahi/services
and buildah copy $ctr entrypoint.sh /opt/entrypoint.sh
and buildah config --cmd '["sh", "/opt/entrypoint.sh"]' $ctr
and buildah commit --rm $ctr $tag
or abort $ctr
