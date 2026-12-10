# noitaforge cask. Regenerated on every tagged release by NoitaForge's
# tools/update_tap.sh (CI, when HOMEBREW_TAP_TOKEN is set); until the first
# release exists the version/sha below are placeholders and brew install
# fails by design rather than pointing at a missing asset.
cask "noitaforge" do
  version "0.0.0"
  sha256 "0" * 64

  url "https://github.com/PylotLight/NoitaForge/releases/download/v#{version}/NoitaForge-setup.dmg"
  name "NoitaForge"
  desc "Noita, recompiled natively for Apple Silicon"
  homepage "https://github.com/PylotLight/NoitaForge"

  app "NoitaForge.app"
end