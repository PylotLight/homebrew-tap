class Hemvm < Formula
  desc "Manage Linux VMs, Docker and k3s on Apple silicon"
  homepage "https://github.com/PylotLight/hemvm"
  url "https://github.com/PylotLight/hemvm/releases/download/v0.5.2/hemvm-0.5.2-macos-arm64.tar.gz"
  version "0.5.2"
  sha256 "303947a9b70281ab156239c027ac8af9a46d6d0e51bd77cae7f0df85547e63e0"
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
