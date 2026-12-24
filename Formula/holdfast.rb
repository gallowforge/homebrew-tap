# Written by scripts/update-formulas.py from the tool's latest release.
# To change this file, change the script.
class Holdfast < Formula
  desc "Memory for coding agents in which every fact carries a check that proves it"
  homepage "https://gallowforge.dev/holdfast/"
  license "MIT"

  bottle do
    root_url "https://github.com/gallowforge/homebrew-tap/releases/download/holdfast-0.2.0"
    sha256 cellar: :any_skip_relocation, arm64_big_sur: "8075fbed95f969b0348f79b2475aa6ed04fb8779899581b5560332a1434b3b25"
    sha256 cellar: :any_skip_relocation, big_sur:       "292cf1c5b72efabac2826498d1b37551479d196f51e50c96bc964a2f41eccb26"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "ffdb507de91da478186f44b969957ead941874287e11da95626b18a927633a47"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "fe90ec9cbf4cbd3c160803f3466a6ec89537a1d148aebe967c84d4ce15b4d08e"
  end

  on_macos do
    on_arm do
      url "https://github.com/gallowforge/holdfast/releases/download/v0.2.0/holdfast-darwin-arm64"
      sha256 "d81db17a570dfbb12e2955ec09551bfafe0ac0f6144f07eea245d4a146672841"
    end
    on_intel do
      url "https://github.com/gallowforge/holdfast/releases/download/v0.2.0/holdfast-darwin-amd64"
      sha256 "471578ef252e6b10220e22e0ee98c90e825a15489f700c78c77faafcf2955fc2"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/gallowforge/holdfast/releases/download/v0.2.0/holdfast-linux-arm64"
      sha256 "71bf0b88f3e078cae62184893aceec7131489291eacaa9f155c0ebf5e08a97e8"
    end
    on_intel do
      url "https://github.com/gallowforge/holdfast/releases/download/v0.2.0/holdfast-linux-amd64"
      sha256 "978c92ba44808e33ad2dc27c3e6212c32f5c3f243b0e49516c5e2767fe5a00a5"
    end
  end

  def install
    bin.install Dir["holdfast-*"].first => "holdfast"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/holdfast --version")
  end
end
