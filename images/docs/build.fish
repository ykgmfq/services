#!/usr/bin/fish
function abort
    buildah rm $argv
    exit 1
end
set tag (basename (pwd))
set uid 879
set log_dir /tmp/log
set pre_consume /usr/src/paperless/scripts/removepassword.py
set config --env USERMAP_UID=$uid --env USERMAP_GID=$uid
set --append config --env PAPERLESS_LOGGING_DIR=$log_dir --env PAPERLESS_PRE_CONSUME_SCRIPT=$pre_consume
echo "User ID | $uid"
set ctr (buildah from --pull ghcr.io/paperless-ngx/paperless-ngx:latest)
and buildah add $ctr install.sh /tmp/install.sh
and buildah add $ctr removepassword.py /tmp/removepassword.py
and buildah run $ctr bash /tmp/install.sh $log_dir $pre_consume
and buildah config $config $ctr
and buildah commit --rm $ctr $tag
or abort $ctr
