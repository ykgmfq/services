# Agent Instructions

This is a homelab infrastructure project that manages containerized services on a single host via Podman Quadlets, systemd, Caddy as the ingress, and ZFS storage.
Image builds are described in [images/CLAUDE.md](images/CLAUDE.md), and deployment in [systemd/CLAUDE.md](systemd/CLAUDE.md).

## Conventions

- Service name = directory name = image tag = systemd unit name
- Fish shell for all scripts — no bash; chain commands with `and`/`or`, not `&&`/`||`
- Buildah for image construction — no Dockerfile
- Never write in-place backup copies onto a ZFS dataset, because the duplicated blocks inflate every later snapshot; use `zfs snapshot`
- In GitHub Actions, longer `run:` blocks live in `.github/scripts/` and are referenced from the step; one-liners stay inline
- Shell scripts avoid backslash line continuations; use intermediate variables instead
- Run the `docs-curator` agent as the last step before handing off any task that changed code, config, or prose
