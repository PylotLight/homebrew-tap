# HemVM — macOS VM manager running Hemlin OS (CLI: hemvm).
#
# The whole hemvm repo tarball is the source unit: cli/ consumes boot/
# (hemlin.boot) as a path dependency, so a cli-only tarball cannot
# build. Blood 0.0.26 (the workspace pin) is a build-time
# requirement; the install fails loudly with instructions when it is
# absent. The installed-prefix launcher lives in libexec and the CLI
# finds it via HEMVM_VM_LAUNCHER when set.
#
# Plan, wiring decisions and the N4 gate: docs/formula-plan.md in
# PylotLight/hemlin (this tap is the canonical home of the formula;
# the deleted umbrella's formula/ copy was only a mirror).
require "tmpdir"

class Hemvm < Formula
  desc "HemVM — macOS VM manager running Hemlin OS (CLI: hemvm)"
  homepage "https://github.com/PylotLight/hemvm"
  url "https://github.com/PylotLight/hemvm/releases/download/v0.4.0/v0.4.0.tar.gz"
  sha256 "8debe6c16ff30c0686d809031ae7e3a7e48b1e09e48f34eacfcb6033a6a09fe7"
  license "MIT"

  # The OS pin: the Hemlin OS release this HemVM release is qualified
  # against — Hemlin OS v0.4.0 (repo PylotLight/hemlin: signed ARM64
  # bootstrap + x86_64 minimal-base, Thorn runtime/reference seeds
  # signed with the release key whose public half is release.der).
  OS_PIN_VERSION = "0.4.0".freeze

  # No brew dependency for the compiler: the Xcode CLT provides clang
  # (a brew "clang" formula does not exist); Blood 0.0.26 is the loud
  # build prerequisite the install enforces below.

  def install
    # brew's build PATH can sandbox the user bin out, so fall back to
    # the prefix link before giving up with the loud prerequisite.
    blood = which("blood") ||
            (File.executable?(pb = "#{HOMEBREW_PREFIX}/bin/blood") ? pb : nil)
    odie "hemvm builds with Blood 0.0.26: run `brew install anomalyco/tap/blood && blood toolchain install 0.0.26` first" \
      unless blood
    # The CLI links the vendored Thorn SDK: workspace.blood consumes
    # thorn/sdk/{src,pkg,psychoscript} as workspace members, and the
    # SDK is generated per build host (gitignored — the tarball never
    # carries it). `blood run tools -- build cli` stages it (rebuilds
    # only when the vendored sources are newer than its stamp) and
    # then runs build-app over the whole workspace — the tool that
    # links the native objects in; plain `blood build` compiles the
    # same objects but omits them (the gate's first 0.3.0 attempt died
    # at _thorn_unpack_runtime). The SDK's build scripts call `brew`
    # and `cmake` for their prefix lookups and native build, and the
    # sandboxed build PATH carries neither — the PATH below hands over
    # both directories the build needs, wherever this install runs.
    had_blood = ENV.key?("BLOOD")
    old_blood = ENV["BLOOD"]
    old_path = ENV["PATH"]
    ENV["BLOOD"] = blood
    blood_dir = begin
      File.dirname(File.realpath(blood))
    rescue StandardError
      "#{HOMEBREW_PREFIX}/bin"
    end
    # The SDK's native build needs brew and cmake — both live in the
    # prefix's bin (the sandboxed PATH carries neither), while blood
    # itself may resolve outside it; hand both directories over.
    ENV["PATH"] = ["#{blood_dir}", "#{HOMEBREW_PREFIX}/bin", ENV["PATH"]].join(":")
    # blood refuses its object cache inside the source checkout, and
    # brew's sandboxed HOME points at it — keep the cache outside.
    cache = Dir.mktmpdir("hemvm-blood-cache")
    had = ENV.key?("BLOOD_CACHE_DIR")
    old = ENV["BLOOD_CACHE_DIR"]
    ENV["BLOOD_CACHE_DIR"] = cache
    system "blood", "run", "tools", "--", "build", "cli"
    had ? ENV["BLOOD_CACHE_DIR"] = old : ENV.delete("BLOOD_CACHE_DIR")
    had_blood ? ENV["BLOOD"] = old_blood : ENV.delete("BLOOD")
    ENV["PATH"] = old_path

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
    assert_match "cluster up", shell_output("#{bin}/hemvm --help")
    assert_match "cluster status", shell_output("#{bin}/hemvm --help")
    assert_match "cluster connect", shell_output("#{bin}/hemvm --help")
    assert_match "interactive", shell_output("#{bin}/hemvm --help")
  end
end