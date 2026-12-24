# Written by scripts/update-formulas.py from the tool's latest release.
# To change this file, change the script.
class Seaward < Formula
  desc "Which ports on a Linux server can be reached, and the rule that decides each"
  homepage "https://gallowforge.dev/seaward/"
  license "MIT"

  bottle do
    root_url "https://github.com/gallowforge/homebrew-tap/releases/download/seaward-0.1.4"
    sha256 cellar: :any_skip_relocation, arm64_big_sur: "61fe32542efc5decea59b0d9c949d51c336833d4fbde9fb8e2895121b644d2ed"
    sha256 cellar: :any_skip_relocation, big_sur:       "aba6a24a33ae8401ef771a2e27cbcbddb323d2bd60cdecd16479af8044c13b59"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "dadce7e81fed3a5b7c4177547ed5f3d42e6e747e3e2a651f40e34bebfa0b638b"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "6a45d1a3e36e385b04ce1f39aefe23bbc3abc1f47bc2368727abd1c1d93e3523"
  end

  on_macos do
    on_arm do
      url "https://github.com/gallowforge/seaward/releases/download/v0.1.4/seaward-darwin-arm64"
      sha256 "781eacc7d6c9d15e5800b3a0c9766d6f3495213aba347e77506b1ed06bd81d00"
    end
    on_intel do
      url "https://github.com/gallowforge/seaward/releases/download/v0.1.4/seaward-darwin-amd64"
      sha256 "4d8afbe77ecc5c4cc5772db36656c7bd31a04685245013df2b2f1d02880f6795"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/gallowforge/seaward/releases/download/v0.1.4/seaward-linux-arm64"
      sha256 "9fc175dbf357c09af6d20be9537f2a15d46c2c852ce0a9735615958d641f5c8c"
    end
    on_intel do
      url "https://github.com/gallowforge/seaward/releases/download/v0.1.4/seaward-linux-amd64"
      sha256 "f2d52d0f5475cc6f0e5bcaeab3bea34af0410c28ff05c934ebf216ca6cdf5b9e"
    end
  end

  def install
    bin.install Dir["seaward-*"].first => "seaward"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/seaward --version")
  end
end
