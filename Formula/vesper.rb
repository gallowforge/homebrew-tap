# Written by scripts/update-formulas.py from the tool's latest release.
# To change this file, change the script.
class Vesper < Formula
  desc "Read-only dashboard for a Linux home server: services, backups and alerts"
  homepage "https://gallowforge.dev/vesper/"
  url "https://github.com/gallowforge/vesper/releases/download/v3.0.2/vesper-linux-amd64"
  sha256 "8ad2e0de4121b427d316b1b9d72fdfa6e2fe06c52fda1ce2f3de9b03cb61737c"
  license "MIT"

  bottle do
    root_url "https://github.com/gallowforge/homebrew-tap/releases/download/vesper-3.0.2"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "7eb950c011625008bc5ae03387bbc5ace1bf63d09a74f2dde3c08bf1f5bd24e7"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "fea3edfa52440fcce5e35f9f859f475d411889ba7f1b8759edf5bd98f62d0693"
  end

  depends_on :linux

  on_linux do
    on_arm do
      url "https://github.com/gallowforge/vesper/releases/download/v3.0.2/vesper-linux-arm64"
      sha256 "e3a2969b7d2ad48c12068096fb06cf5c90d3109cf84c0af247419f2356c32f04"
    end
  end

  def install
    bin.install Dir["vesper-*"].first => "vesper"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/vesper --version")
  end
end
