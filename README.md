# homebrew-tap

One tap for everything I ship on macOS — casks for apps, formulas for the CLIs.

## Use it

```sh
brew tap PylotLight/tap             # once per machine
brew install <name>                 # formula or cask, by name
```

The tap step and the install step are separate: tap once, then every
formula and cask installs by its bare name. Homebrew 7 trusts
non-official taps per user — if the install refuses the tap as
untrusted, run `brew trust pylotlight/tap` once, then install by name.
The tap-qualified form (`brew install PylotLight/tap/<name>`) stays
valid; the by-name path is the documented one.

## What's in here

| Name | Kind | What |
| --- | --- | --- |
| `blobfish` | cask | Fast native Azure Blob Storage explorer — [Blobfish](https://github.com/PylotLight/Blobfish) |
| `dropfish` | cask | Blood-native drop-down terminal for macOS — [Dropfish](https://github.com/PylotLight/Dropfish) |
| `hemvm` | formula | macOS VM manager running Hemlin OS — [hemvm](https://github.com/PylotLight/hemvm) |
| `inkfish` | cask | Menu-bar quick capture with AI inbox-to-project note flow — [Inkfish](https://github.com/PylotLight/Inkfish) |
| `noitaforge` | cask | Noita, recompiled natively for Apple Silicon — [NoitaForge](https://github.com/PylotLight/NoitaForge) |
| `rowfish` | cask | PostgreSQL-first desktop database client with MongoDB support — [Rowfish](https://github.com/PylotLight/Rowfish) |
| `surffish` | cask | A focused desktop browser with an adjustable sidebar and SOCKS5 proxy support — [Surffish](https://github.com/PylotLight/Surffish) |

Casks ship built by each project's release workflow; every cask is refreshed
automatically on every release by that project's tap-update script
(`tools/update_tap.sh` in NoitaForge, `scripts/update-tap.ts` in the fish apps,
`scripts/update-tap.sh` in Dropfish). Until a release
exists, a placeholder version/sha makes `brew install` fail by design.