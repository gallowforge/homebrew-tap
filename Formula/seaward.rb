# Written by scripts/update-formulas.py from the tool's latest release.
# To change this file, change the script.
class Seaward < Formula
  desc "Which ports on a Linux server can be reached, and the rule that decides each"
  homepage "https://gallowforge.dev/seaward/"
  license "MIT"

  bottle do
    root_url "https://github.com/gallowforge/homebrew-tap/releases/download/seaward-0.1.5"
    sha256 cellar: :any_skip_relocation, arm64_big_sur: "3e8893cd73c53f9a44b122f42631c566695927427dec50b85f6e66f5e58d7b06"
    sha256 cellar: :any_skip_relocation, big_sur:       "8d69488724f784da08e956a59d25c47411178c8a4ed9090bc270e44949c567cc"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "ae075088a9a155fb1be21260aedc533702777a0d8e6047c6b83194da0dc3c29f"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "3590799cb9eb630268e50bbe148a1f5c91b877891c533a5bd633d7ca018bcbbe"
  end

  on_macos do
    on_arm do
      url "https://github.com/gallowforge/seaward/releases/download/v0.1.5/seaward-darwin-arm64"
      sha256 "d6c12a8f3c2fc671332faaaec56d6b50d33401b4e8dc49f2f999bf13e835476b"
    end
    on_intel do
      url "https://github.com/gallowforge/seaward/releases/download/v0.1.5/seaward-darwin-amd64"
      sha256 "e367789a262c18a9b6eba33230d707e2aa53d147c19347d81aab4ae4a3cb0808"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/gallowforge/seaward/releases/download/v0.1.5/seaward-linux-arm64"
      sha256 "a492554b00cbd849f274904dc01e6ce5fbf07e7b93dbc92a8796be1d40205a1d"
    end
    on_intel do
      url "https://github.com/gallowforge/seaward/releases/download/v0.1.5/seaward-linux-amd64"
      sha256 "e4ca8fe2044f53b64bffd4c04ac6415fa0f112a878474fa51bdb806e552099f2"
    end
  end

  def install
    bin.install Dir["seaward-*"].first => "seaward"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/seaward --version")
  end
end
