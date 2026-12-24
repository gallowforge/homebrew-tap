# Written by scripts/update-formulas.py from the tool's latest release.
# To change this file, change the script.
class Holdfast < Formula
  desc "Memory for coding agents in which every fact carries a check that proves it"
  homepage "https://gallowforge.dev/holdfast/"
  license "MIT"

  bottle do
    root_url "https://github.com/gallowforge/homebrew-tap/releases/download/holdfast-0.2.4"
    sha256 cellar: :any_skip_relocation, arm64_big_sur: "784b964df11fd71db53b9e1d0aa0e07a68526b09a42d89b5dd9b42197e9acd47"
    sha256 cellar: :any_skip_relocation, big_sur:       "e3268942f41104ac0de4550b792cf8515198e3b385ef3240852b345abb3705e6"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "b4ddc6ffbb2cad2a218826ee0c376bb377ad2ed8b27811770cef12780768aefd"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "2d9746b73de373d049a0c35847dc51be1c83eb679d32f15fa2b072c65146a48a"
  end

  on_macos do
    on_arm do
      url "https://github.com/gallowforge/holdfast/releases/download/v0.2.4/holdfast-darwin-arm64"
      sha256 "611e4a51c6bdd9a33dda9c5abb9520f05eefb8461690409bd34bd5a54d756c32"
    end
    on_intel do
      url "https://github.com/gallowforge/holdfast/releases/download/v0.2.4/holdfast-darwin-amd64"
      sha256 "2baae2bff7f19eb28db03b8e26ce6b36f3ef0a28a1a3c1b3b1232232b4beea74"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/gallowforge/holdfast/releases/download/v0.2.4/holdfast-linux-arm64"
      sha256 "5d5c6b612ba42fdc7cef3a0787a111c18cadeafee156cc84527f89a4a012028e"
    end
    on_intel do
      url "https://github.com/gallowforge/holdfast/releases/download/v0.2.4/holdfast-linux-amd64"
      sha256 "9cc317bb154be7cd0ab8cef6eaa248e5a0e4d86946d3b93e1f1f14abc3748dd9"
    end
  end

  def install
    bin.install Dir["holdfast-*"].first => "holdfast"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/holdfast --version")
  end
end
