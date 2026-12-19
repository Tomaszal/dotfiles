---
description: General operating rules and Den conventions.
applyTo: "**"
---

## Operating Rules

- Read `README.md` for setup, repository layout, and development commands.
- Keep documentation alongside what it describes, using local READMEs to link related guides instead of a separate top-level docs directory.
- Determine the active machine with `hostname`.
- Define development commands and task orchestration in Moon.
- When adding generated files to `.gitignore`, update `.moon/workspace.yaml` `hasher.ignorePatterns` so Moon does not hash them; check the result with `moon hash`.
- Prefer shared aspects and defaults unless the user asks for a host-specific change.
- Use unstable as the primary `nixpkgs` input. Select stable NixOS releases through nixpkgs-multiverse.
- Prefer `mv.fast.latest` for applications and standalone tools. Keep `fastFallback` at its default `throw` so missing cached builds do not silently fall back to source builds.
- Use host `pkgs` for the system base, ABI-coupled components, and package construction. Use a fast package's `.eval` when consumers require derivation metadata. Keep explicit exceptions for unsuitable or missing cached builds and custom or flake packages.
- Use the NixOS MCP server for NixOS package and option lookups when available.
- When adding flake inputs, avoid duplicating dependencies already present in the flake. Use `inputs.<dependency>.follows = "<existing-input>"` for shared dependencies such as `nixpkgs`, `nixpkgs-unstable`, `flake-parts`, and other common inputs unless there is a concrete reason to keep a separate lock node.
- New files that affect Nix evaluation must be tracked or staged before running Nix commands; Git flakes cannot see completely untracked files. If staging only for evaluation, say so explicitly.
- Do not run `nix flake check` as the default validation step.
- Validate system changes by building only the active host with `moon run repo:nixos/build`; use `-- --hostname <host>` only for host-specific changes, and use `nix eval` instead of full builds to sanity-check other hosts without pulling their closures.
- Do not boot a VM with `moon run repo:nixos/vm` by default; reserve it for complex runtime, boot, or integration changes, or when explicitly requested (ask before booting one if unsure). When running a VM test, request `/dev/kvm` access if needed, confirm the guest boots, inspect relevant services and logs with `systemctl` and `journalctl`, shut down the guest, wait for the VM process to exit, and remove only the `<host>.qcow2` disk image created for that test.
- Ask before editing `facter.json`, `disko.nix`, key-related files, or user identity configuration.
- Manage global agent skills declaratively in provider modules under `modules/agents/skills/` unless explicitly requested as unmanaged. Activation preserves `unmanaged/` and `unmanaged-*/` directories at each skill root and removes other undeclared content. Prefer grouping unmanaged skills under one `unmanaged/` directory to avoid clutter; use `unmanaged-*` directories when the harness does not discover nested skills.
- Keep agent harness configuration and global instructions under `modules/agents/`, and MCP integrations alongside their owning modules. Edit repository instructions under `.apm/` and regenerate deployed files with `moon run repo:agents/sync`.

## Den Conventions

- Shared defaults usually belong under `den.default`.
- Reusable features usually belong under `den.aspects.<name>`.
- Host composition belongs in `modules/hosts/<host>/host.nix`.
- Host-specific system configuration can live in `den.aspects.<host>.nixos` or files imported by that host aspect.
- User-facing features should generally be included through `den.aspects.<host>.provides.to-users`.
- Prefer Den batteries over ad-hoc plumbing when they exist.
- For per-system flake inputs, use `inputs'.<input>.packages.<name>` or the input's per-system output shape instead of `inputs.<input>.packages.${pkgs.system}.<name>`.
- For per-system self outputs, use `self'.packages.<name>` or the relevant per-system output instead of indexing `self.packages.${pkgs.system}`.
- Request `inputs'` and `self'` from the module argument set where they are used. They may be provided by Den inside `nixos`, `homeManager`, `perSystem`, or aspect module scopes, not necessarily at the outer file scope.
- Avoid adding nixpkgs overlays just to expose a package from another flake. Prefer direct flake package references unless an overlay is explicitly needed.
- If a package is missing from stable and unstable nixpkgs, check NUR before packaging manually. Use `https://nur.nix-community.org/index.json` or `https://github.com/nix-community/nur-combined` for discovery, and prefer `github:nix-community/NUR` as the flake input.
