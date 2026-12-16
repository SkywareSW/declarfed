# declarfed

Declarative configuration for Fedora, including Asahi Fedora Remix on Apple Silicon. The Fedora sibling of declarch: describe the system in `.fed` files (TOML syntax) and `declarfed` makes the machine match. Idempotent, with generations and rollback.

## Install
```bash
./install.sh            # installs to /usr/local/bin, creates /etc/declarfed, runs `declarfed init`
./install.sh uninstall  # removes the tool, keeps your config
```
Needs Python 3.11+ (stock on current Fedora). Optional: `flatpak`, `snapper`, `firewalld`, `grubby`.

## Workflow
| Command | Does |
|---|---|
| `declarfed init` | Generate `/etc/declarfed/configuration.fed` from the current system |
| `declarfed check` | Validate syntax, imports, section names |
| `declarfed plan` | Dry run |
| `sudo declarfed apply` | Make the system match |
| `sudo declarfed upgrade` | `dnf upgrade --refresh`, then apply |
| `sudo declarfed edit` | Open in `$EDITOR`, then check + plan |
| `declarfed generations` | List saved generations |
| `sudo declarfed rollback [id]` | Re-apply an earlier generation |

`-c PATH` uses another entry file.

## One file, optional split
Everything lives in `/etc/declarfed/configuration.fed`. To organize, add `imports = ["packages.fed", "modules/*.fed"]`. Paths are relative to the importing file, globs work, imports nest. Lists are concatenated, tables merged, scalars from the importing file win. `source` and `links` paths are relative to the config folder. See `example/split/`.

## Sections
- **[system]** `hostname`, `timezone`, `locale` (via localectl), `keymap`
- **[repos]** `rpmfusion = ["free", "nonfree"]`, `copr = ["user/project"]`
- **[packages]** `dnf`, `flatpak`; `prune = true` removes packages you declared earlier and later deleted from the list (`dnf remove`)
- **[services]** `enable`, `disable` (systemd, `--now`)
- **[firewall]** `services`, `ports` (firewalld, permanent, reloaded after changes; enable `firewalld` in `[services]`)
- **[users.NAME]** `shell`, `groups` (additive)
- **[sysctl]**, **[environment]**, **[kernel] modules** write files under `/etc`
- **[kernel] args** adds kernel arguments with `grubby`
- **[files."/path"]** `content` or `source`, optional `mode`; files dropped from the config are removed
- **[links]** symlinks for dotfiles; an existing real file is moved to `*.declarfed-bak`
- **[hooks]** `pre_apply`, `post_apply`

## Asahi notes
- Apple Silicon is aarch64: every package and Flatpak you declare must exist for aarch64 (for example Spotify's Flatpak is x86_64 only).
- `init` lists user-installed packages, which on a fresh install includes base system packages such as the Asahi kernel. Keep `prune = false` until you've trimmed the list.
- `[kernel] args` uses `grubby`; check it behaves with Asahi's boot chain before relying on it.

## Limitations
Not NixOS: no atomic builds or version pinning; rollback re-applies config (use snapper snapshots for filesystem-level revert). Package groups (`@group`) aren't supported yet. Untested on a live system as of 0.1.0.
