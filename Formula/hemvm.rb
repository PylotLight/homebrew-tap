# HemVM — macOS VM manager running Hemlin OS (CLI: hemvm).
#
# The whole hemvm repo tarball is the source unit: cli/ consumes boot/
# (hemlin.boot) as a path dependency, so a cli-only tarball cannot
# build. Blood 0.0.25 (the workspace pin) is a build-time
# requirement; the install fails loudly with instructions when it is
# absent. The installed-prefix launcher lives in libexec and the CLI
# finds it via HEMVM_VM_LAUNCHER when set.
#
# Plan, wiring decisions and the N4 gate: hemlin's
# docs/formula-plan.md (umbrella repo).
require "tmpdir"

class Hemvm < Formula
  desc "HemVM — macOS VM manager running Hemlin OS (CLI: hemvm)"
  homepage "https://github.com/PylotLight/hemvm"
  url "https://github.com/PylotLight/hemvm/releases/download/v0.3.0/v0.3.0.tar.gz"
  sha256 "dafd847e1c8ed90b9e19a5d2c6d0ec0b9b88b696c0ba373f0afa790d01be41bc"
  license "MIT"

  # The OS pin: the Hemlin OS release this HemVM release is qualified
  # against — hemlin-os v0.2.0 (the live-environment artifact: the
  # three single-device boots, the gate VM and the Mac controls in
  # hemlin's docs/nas-hardware-install.md §7).
  OS_PIN_VERSION = "0.2.0".freeze

  # No brew dependency for the compiler: the Xcode CLT provides clang
  # (a brew "clang" formula does not exist); Blood 0.0.25 is the loud
  # build prerequisite the install enforces below.

  def install
    # brew's build PATH can sandbox the user bin out, so fall back to
    # the prefix link before giving up with the loud prerequisite.
    blood = which("blood") ||
            (File.executable?(pb = "#{HOMEBREW_PREFIX}/bin/blood") ? pb : nil)
    odie "hemvm builds with Blood 0.0.25: run `brew install anomalyco/tap/blood && blood toolchain install 0.0.25` first" \
      unless blood
    # The CLI links the vendored Thorn SDK: workspace.blood consumes
    # thorn/sdk/{src,pkg,psychoscript} as workspace members, and the
    # SDK is generated per build host (gitignored — the tarball never
    # carries it). Stage it here; thorn-sdk.sh rebuilds only when the
    # vendored sources are newer than its stamp and takes the found
    # blood through BLOOD. The SDK's build scripts call `brew` for
    # their prefix lookups (THORN_OPT, openssl/xz/zstd) and the
    # sandboxed build PATH has none — hand it the prefix's bin.
    had_blood = ENV.key?("BLOOD")
    old_blood = ENV["BLOOD"]
    old_path = ENV["PATH"]
    ENV["BLOOD"] = blood
    ENV["PATH"] = "#{HOMEBREW_PREFIX}/bin:#{ENV["PATH"]}"
    system "bash", "scripts/thorn-sdk.sh"
    had_blood ? ENV["BLOOD"] = old_blood : ENV.delete("BLOOD")
    ENV["PATH"] = old_path
    cd "cli" do
      # blood refuses its object cache inside the source checkout, and
      # brew's sandboxed HOME points at it — keep the cache outside.
      cache = Dir.mktmpdir("hemvm-blood-cache")
      had = ENV.key?("BLOOD_CACHE_DIR")
      old = ENV["BLOOD_CACHE_DIR"]
      ENV["BLOOD_CACHE_DIR"] = cache
      system blood, "build", "--release", "--opt", "z", "--lto", "full",
             "-o", "../bin/hemvm"
      had ? ENV["BLOOD_CACHE_DIR"] = old : ENV.delete("BLOOD_CACHE_DIR")
    end

    # Native VZ launcher, built by hemvm itself from vm/hemvm-vm.m.
    system "bin/hemvm", "native", "build"

    bin.install "bin/hemvm"
    libexec.install "bin/hemvm-vm"

    # Completions + man page (cli/completions/, cli/man/ in the repo).
    (share/"zsh/site-functions").install "cli/completions/hemvm.zsh" => "_hemvm"
    (share/"fish/vendor_completions.d").install "cli/completions/hemvm.fish"
    man1.install "cli/man/hemvm.1"
  end

  def caveats
    <<~EOS
      HemVM runs Hemlin OS guests. This release is pinned to Hemlin OS
      #{OS_PIN_VERSION}; the VM verifies the image MANIFEST (sha256)
      before first boot, so a mismatched pin fails closed.
      Uninstalling hemvm never deletes guest data: the ~/.hemlin-vm
      native tree, the ~/.hemlin-lima-* homes and the hemlin /
      hemlin-native docker contexts are untouched by brew uninstall.
      The native launcher lives in libexec; hemvm finds it via
      HEMVM_VM_LAUNCHER when set.
    EOS
  end

  test do
    assert_match "hemvm #{version}", shell_output("#{bin}/hemvm --version")
    assert_match "usage: hemvm", shell_output("#{bin}/hemvm --help")
  end
end