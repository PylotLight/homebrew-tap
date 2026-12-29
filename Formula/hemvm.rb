class Hemvm < Formula
  desc "Manage Linux VMs, Docker and k3s on Apple silicon"
  homepage "https://github.com/PylotLight/hemvm"
  url "https://github.com/PylotLight/hemvm/releases/download/v0.4.0/hemvm-0.4.0-macos-arm64.tar.gz"
  version "0.4.0"
  sha256 "408c0c6d96aa40abe1679859c31b92c5dc73db8f448d88fe704db640d776e960"
  license "MIT"
  revision 1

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
      For managed Docker guests, install Lima and the Docker CLI with
        brew install lima docker
      For Kubernetes, also install kubectl and run hemvm start -k.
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
