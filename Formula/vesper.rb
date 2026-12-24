# Written by scripts/update-formulas.py from the tool's latest release.
# To change this file, change the script.
class Vesper < Formula
  desc "Read-only dashboard for a Linux home server: services, backups and alerts"
  homepage "https://gallowforge.dev/vesper/"
  url "https://github.com/gallowforge/vesper/releases/download/v3.0.0/vesper-linux-amd64"
  sha256 "33c6fdaf76fd73d046b5e93834e7a8c439728eaa9265ddc748b070503595fadf"
  license "MIT"

  depends_on :linux

  on_linux do
    on_arm do
      url "https://github.com/gallowforge/vesper/releases/download/v3.0.0/vesper-linux-arm64"
      sha256 "c95a51ba8c5fca530e55e71cdcc0e6a6b5007f4f4e2b3aa3595108115d70de3f"
    end
  end

  def install
    bin.install Dir["vesper-*"].first => "vesper"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/vesper --version")
  end
end
