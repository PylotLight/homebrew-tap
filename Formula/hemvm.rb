class Hemvm < Formula
  desc "Manage Linux VMs, Docker and k3s on Apple silicon"
  homepage "https://github.com/PylotLight/hemvm"
  url "https://github.com/PylotLight/hemvm/releases/download/v0.5.0/hemvm-0.5.0-macos-arm64.tar.gz"
  version "0.5.0"
  sha256 "277a609dae2e6ffdf8d3737961521946dedc82af7081d7e3ec52902e8b9e34e8"
  license "MIT"

  depends_on arch: :arm64
  depends_on macos: :sequoia

  def install
    # Keep the launcher beside the CLI for native_launcher's sibling lookup.
    bin.install "bin/hemvm", "bin/hemvm-vm"
    libexec.install_symlink bin/"hemvm-vm"
    zsh_completion.install "completions/hemvm.zsh" => "_hemvm"
    fish_completion.install "completions/hemvm.fish"
    man1.install "hemvm.1"
    doc.install "THIRD_PARTY.md", "REVISION"
  end

  def caveats
    <<~EOS
      For managed Hemlin OS guests (Docker + k3s, no Lima or Fedora required), install:
        brew install docker kubectl e2fsprogs openssl@3
      Run `hemvm start -k` or `hemvm i`.
      Set HEMVM_PRESET=reference before first start to include the Hemlin NAS portal.
      Uninstalling HemVM leaves guest disks and contexts in place.
    EOS
  end

  test do
    assert_equal "hemvm #{version}", shell_output("#{bin}/hemvm --version").strip
    assert_match "cluster status", shell_output("#{bin}/hemvm interactive --help")
    assert_predicate bin/"hemvm-vm", :executable?
    assert_match "install", shell_output("#{bin}/hemvm pkg --help")
  end
end
