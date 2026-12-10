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

Casks ship DMGs built by the project's release workflow; the `noitaforge` cask is refreshed
automatically on every tagged release (see NoitaForge's `tools/update_tap.sh`). Until a release
exists, its placeholder version/sha make `brew install` fail by design.