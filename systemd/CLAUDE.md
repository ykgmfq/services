# Deployment Concerns

This directory holds the Podman Quadlet files that define how services run on the host.

Single-container services use a `*.container` quadlet.
Multi-container services use a `*.kube` quadlet that references a Kubernetes Pod v1 YAML file (`*.yml`).
A service whose network is not joined by `ingress.container` is an internal service, reachable only by other containers or the host.

Deploy with `fish sync.fish`, then `systemctl isolate multi-user` to stop all prod services and `systemctl start prod.target` to start them with the new config.
`sync.fish` skips markdown files, so the `*.md` files here are not deployed.

Secrets are podman secrets in two formats that register differently; read [secrets.md](secrets.md) before adding or changing one.

## Storage

`/srv/containers/<service>/` holds persistent data and is covered by ZFS snapshots; PostgreSQL data lives in its `db/` subdirectory.
`/srv/containers/ephemeral/` holds caches and downloads, including this repo, and is not backed up.
Podman PVCs are ephemeral managed volumes.
`dmpoepperl/persist` and `dmpoepperl/ephemeral` mount at `/srv/containers` and `/srv/containers/ephemeral`, and every service dataset underneath inherits its path.
`dmpoepperl/persist/virt` is the one exception, mounted at `/var/lib/libvirt/images` for libvirt's own SELinux labeling.
