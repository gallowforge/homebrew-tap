# Written by scripts/update-formulas.py from the tool's latest release.
# To change this file, change the script.
class Seaward < Formula
  desc "Which ports on a Linux server can be reached, and the rule that decides each"
  homepage "https://gallowforge.dev/seaward/"
  license "MIT"

  bottle do
    root_url "https://github.com/gallowforge/homebrew-tap/releases/download/seaward-0.1.3"
    sha256 cellar: :any_skip_relocation, arm64_big_sur: "1f6ed20bc9feda767da137be340257005f1992ca15967d2dc487984e6fca34fc"
    sha256 cellar: :any_skip_relocation, big_sur:       "3d6cefc0b0c85fb2d6bc27c6cb85be5f206ef44d294546574efab1ad3af97146"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "14671576b711aa9fe6c3970490330c3ec0e50b798c3c9999f586fa5d7fa861bb"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "dd1789fb5d3fe0959968c1c3faf2f86ef2a6ba28aae309b8372d205fb7acabae"
  end

  on_macos do
    on_arm do
      url "https://github.com/gallowforge/seaward/releases/download/v0.1.3/seaward-darwin-arm64"
      sha256 "2f9c8a8554482df7575276e1f9e189f6c5548e4f51a4832da4fc7455fbeedee8"
    end
    on_intel do
      url "https://github.com/gallowforge/seaward/releases/download/v0.1.3/seaward-darwin-amd64"
      sha256 "6de94ceb91b560412e53f03d2333873c208623dd3c66eee10bfcfc0dfadc15c1"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/gallowforge/seaward/releases/download/v0.1.3/seaward-linux-arm64"
      sha256 "19fc07a0ed5dba0fd82c119f5aef556c53cbc6cea714dd2d28d07b77f91e882d"
    end
    on_intel do
      url "https://github.com/gallowforge/seaward/releases/download/v0.1.3/seaward-linux-amd64"
      sha256 "935964673d8594d037b4b161fe45dbce269036f430832fc0d07e3cf62fbbd727"
    end
  end

  def install
    bin.install Dir["seaward-*"].first => "seaward"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/seaward --version")
  end
end
