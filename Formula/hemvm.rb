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
  sha256 "06fa5edea5f359b8f70e98a396a4efec560199994b806c73ab4ed6e055588ee9"
  license "MIT"

  depends_on "cmake" => :build
  depends_on "openssl@3"
  depends_on "xz"
  depends_on "zstd"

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
    # Match CI. The standalone bootstrap generates the Thorn workspace
    # members before Blood can load tools from the release archive.
    had_blood = ENV.key?("BLOOD")
    old_blood = ENV["BLOOD"]
    old_path = ENV["PATH"]
    ENV["BLOOD"] = blood.to_s
    ENV["PATH"] = [File.dirname(File.realpath(blood)), "#{HOMEBREW_PREFIX}/bin", old_path].join(":")
    had = ENV.key?("BLOOD_CACHE_DIR")
    old = ENV["BLOOD_CACHE_DIR"]
    ENV["BLOOD_CACHE_DIR"] = Dir.mktmpdir("hemvm-blood-cache")
    system "blood", "run", "bootstrap.blood"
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
