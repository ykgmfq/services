#!/usr/bin/fish
function abort
    buildah rm $argv
    exit 1
end
set tag (basename (pwd))
set ctr (buildah from --pull docker.io/authelia/authelia:4)
and buildah copy $ctr configuration.yml /config/configuration.yml
and buildah copy $ctr assets /config/assets
and buildah commit --rm $ctr $tag
or abort $ctr
