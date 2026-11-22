# Image Build Concerns

This directory holds one build context per service that is built locally rather than pulled from a registry.

## The build.fish recipe pattern

Every `build.fish` chains its Buildah steps with `and` and removes the working container through `abort` on failure.
Builds run through the host's templated `image-*` units, which the quadlets pull in through `Wants=`.

Staging directories are created with `mktemp -d -p /var/tmp`, because the host's `/tmp` is a RAM-backed tmpfs and a large staged download such as Nextcloud would sit in memory for the whole build.

## Per-service UIDs

User IDs are fixed per service so that file ownership stays stable across rebuilds and on the host bind mounts.
The assignments live in each service's `build.fish` and quadlet or pod YAML, so grep them before picking a new one.
