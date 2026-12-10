# homebrew-tap

One tap for everything I ship on macOS — casks for apps, formulas when there are any.

## Use it

```sh
brew tap PylotLight/tap
brew install --cask <name>          # or: brew install PylotLight/tap/<name>
```

## What's in here

| Name | Kind | What |
| --- | --- | --- |
| `noitaforge` | cask | Noita, recompiled natively for Apple Silicon — [NoitaForge](https://github.com/PylotLight/NoitaForge) |
| `surffish` | cask | A focused desktop browser with an adjustable sidebar and SOCKS5 proxy support — [Surffish](https://github.com/PylotLight/Surffish) |

Casks ship built by each project's release workflow; the `noitaforge` and `surffish` casks are refreshed
automatically on every release (see NoitaForge's `tools/update_tap.sh` and Surffish's `scripts/update-tap.ts`). Until a release
exists, a placeholder version/sha makes `brew install` fail by design.