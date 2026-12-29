class Hemvm < Formula
  desc "Manage Linux VMs, Docker and k3s on Apple silicon"
  homepage "https://github.com/PylotLight/hemvm"
  url "https://github.com/PylotLight/hemvm/releases/download/v0.4.2/hemvm-0.4.2-macos-arm64.tar.gz"
  version "0.4.2"
  sha256 "1b229579e6994ae0e45dcee680cb5e0632de2fe48d3404d9dd6483a664e8f1a9"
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
