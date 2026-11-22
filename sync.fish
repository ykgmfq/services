#!/usr/bin/fish
cd (status dirname)
# Prints one line per violated rule and fails if there is any.
function lint
    set --local problems
    for file in systemd/*.container
        set name (basename $file .container)
        grep --quiet '^HealthCmd=' $file
        or set --append problems "$name: no HealthCmd"
        grep --quiet '^HealthOnFailure=kill$' $file
        or set --append problems "$name: no HealthOnFailure=kill"
    end

    for file in systemd/*.container systemd/*.kube
        for network in (string replace --regex '^Network=' '' (grep '^Network=.*\.network$' $file))
            test -f systemd/$network
            or set --append problems (basename $file)": network file $network is missing"
        end
    end

    set avail images/ingress/caddy/avail
    set sites images/ingress/caddy/sites
    for file in $avail/*
        set name (basename $file)
        test -L $sites/$name
        or set --append problems "$name: Caddy site is not enabled by a symlink"
    end
    for link in $sites/*
        set name (basename $link)
        test (readlink $link) = ../avail/$name
        or set --append problems "$name: symlink does not point to the matching file in avail"
    end

    for file in systemd/*.container
        for secret in (string replace --regex '^Secret=([^,]+).*' '$1' (grep '^Secret=' $file))
            podman secret exists $secret
            or set --append problems (basename $file)": podman secret $secret does not exist"
        end
    end
    printf '%s\n' $problems
    test (count $problems) -eq 0
end

set problems (lint)
or begin
    printf '%s\n' $problems
    exit 1
end

set output (rclone sync systemd /etc/containers/systemd --exclude '*.md' --log-level INFO --stats 0 --use-json-log 2>&1)
or begin
    printf '%s\n' $output | jq -r '"\(.level): \(.msg)"'
    exit 1
end
set changes (printf '%s\n' $output | jq -r 'select(.level == "info" and .object) | "\(.object): \(.msg)"')
set generator_output (/usr/lib/systemd/system-generators/podman-system-generator -dryrun 2>&1)
if test $status -ne 0
    echo $generator_output
    exit 1
end
# Last line is the verdict, for Ansible's changed_when
if test (count $changes) -gt 0
    printf '%s\n' $changes
    systemctl daemon-reload
    echo changed
else
    echo unchanged
end
