# Written by scripts/update-formulas.py from the tool's latest release.
# To change this file, change the script.
class Holdfast < Formula
  desc "Memory for coding agents in which every fact carries a check that proves it"
  homepage "https://gallowforge.dev/holdfast/"
  license "MIT"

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
