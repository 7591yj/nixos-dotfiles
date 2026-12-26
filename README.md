# nixos-dotfiles

Personal flake for my NixOS and nix-darwin hosts.

## Switch

Interactive shells set `NH_FLAKE="$HOME/nixos-dotfiles"`.

```bash
nr  # nh os switch / nh darwin switch
nrd # nh os switch --dry / nh darwin switch --dry
nb  # nh os build / nh darwin build
```

## Hosts

| Host              | Role   | Hardware                     | System             | Channel  | Notes                                    |
| ----------------- | ------ | ---------------------------- | ------------------ | -------- | ---------------------------------------- |
| `aspen-lap-lavie` | Laptop | NEC Lavie Sol (Intel 226V)   | NixOS              | unstable | [notes](hosts/aspen-lap-lavie/README.md) |
| `cypress-lap-mbp` | Laptop | Apple MacBook Pro 14' (2023) | nix-darwin         | unstable | -                                        |

## Cypress development

- In a worktree with a reviewed, allowed `.envrc` that uses `use flake`, run `direnv exec . cargo check` to reuse the cached Nix shell.
- Keep Cargo's default target directory when possible. For isolated builds, leave `CARGO_TARGET_DIR` unset and pass `--target-dir` to Cargo. Changing the environment variable between builds caused sccache misses on Modulino.
- Check reuse with `sccache --show-stats`. To try incremental compilation and full debug information for one build, run `CARGO_INCREMENTAL=1 CARGO_PROFILE_DEV_DEBUG=2 cargo build`.
- On a fresh Mac, keep OrbStack's include first in `~/.ssh/config` and add `Include ~/.ssh/config.d/aspen-lap-lavie.conf` before any host blocks.

## File Structure

```text
.
├── flake.nix              # flake entrypoint
├── modules/
│   ├── inventory/         # hosts and users
│   ├── aspects/           # reusable roles/features
│   └── renderers/         # builds NixOS and darwin outputs
├── hosts/                 # host-specific config
├── pkgs/                  # custom packages
├── dotfiles/              # raw dotfiles
└── secrets/               # sops-managed secrets
```

## Notes

- This flake uses [Lix](https://lix.systems/).
- [GitHub Actions](.github/workflows/update-flake.yml) automatically updates the flake lock file weekly.
