class Hemvm < Formula
  desc "Manage Linux VMs, Docker and k3s on Apple silicon"
  homepage "https://github.com/PylotLight/hemvm"
  url "https://github.com/PylotLight/hemvm/releases/download/v0.9.1/hemvm-0.9.1-macos-arm64.tar.gz"
  version "0.9.1"
  sha256 "c1078869fd59d5c15775befba7de234ac8e762ebd85ac06cf95dde31d0f6cf6f"
  license "MIT"

  depends_on arch: :arm64
  depends_on macos: :sequoia

  def install
    # Keep the launcher beside the CLI for native_launcher's sibling lookup,
    # and vm/ beside bin/ for runtime-image, isolate and audit migration.
    bin.install "bin/hemvm", "bin/hemvm-vm"
    prefix.install "vm"
    libexec.install_symlink bin/"hemvm-vm"
    zsh_completion.install "completions/hemvm.zsh" => "_hemvm"
    fish_completion.install "completions/hemvm.fish"
    man1.install "hemvm.1"
    doc.install "THIRD_PARTY.md", "REVISION"
  end

  def caveats
    <<~EOS
      For managed Hemlin OS guests (Docker + k3s, no Lima or Fedora required), install:
        brew install docker docker-buildx kubectl e2fsprogs openssl@3
      Run `hemvm i` for guided setup or `hemvm start -k` to connect kubectl.
      New disks default to 50 GiB. Choose capacity at creation, for example:
        hemvm -p dev start --disk 100 -k
      Set HEMVM_PRESET=reference before first start to include the Hemlin NAS portal.
      Uninstalling HemVM leaves guest disks and contexts in place.
    EOS
  end

  test do
    assert_equal "hemvm #{version}", shell_output("#{bin}/hemvm --version").strip
    assert_match "cluster status", shell_output("#{bin}/hemvm interactive --help")
    start_help = shell_output("#{bin}/hemvm start --help")
    assert_match "--disk GIB", start_help
    assert_match "--memory-min GIB", start_help
    assert_match "--preset MODE", start_help
    assert_match "--no-activate", start_help
    assert_predicate bin/"hemvm-vm", :executable?
    assert_match "platforms", shell_output("#{bin}/hemvm pkg --help")
    platforms = shell_output("#{bin}/hemvm pkg platforms --offline --home #{testpath}/thorn --bin #{testpath}/bin --platform linux-arm64")
    assert_match '"guest_service_abi":1', platforms
  end
end
