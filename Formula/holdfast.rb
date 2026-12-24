# Written by scripts/update-formulas.py from the tool's latest release.
# To change this file, change the script.
class Holdfast < Formula
  desc "Memory for coding agents in which every fact carries a check that proves it"
  homepage "https://gallowforge.dev/holdfast/"
  license "MIT"

  bottle do
    root_url "https://github.com/gallowforge/homebrew-tap/releases/download/holdfast-0.2.2"
    sha256 cellar: :any_skip_relocation, arm64_big_sur: "666c7afb0e6c2a013fc10b1a08172003d379f249d0f0aeaadc2691a52fbd18fa"
    sha256 cellar: :any_skip_relocation, big_sur:       "6b155279c9bbd0ff070366d079e6bed64c48eccd9960eec2c3f884a0ba6e4726"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "33c04e1924a49dbaeccef41ace4f9cd57884e0c74395e2f3379b5c4d12864058"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "a6d11fe86859117e42f1fc0647db543c850240779b119493fd5aa465da67e988"
  end

  on_macos do
    on_arm do
      url "https://github.com/gallowforge/holdfast/releases/download/v0.2.2/holdfast-darwin-arm64"
      sha256 "7ce92f2521e9eb7735f8cbfb76a683ca360d9298ad2a803ff09f10ff0aa363f1"
    end
    on_intel do
      url "https://github.com/gallowforge/holdfast/releases/download/v0.2.2/holdfast-darwin-amd64"
      sha256 "b218a428f3225cdfe0d6c963e00d8c3f7385d095ef1ce56783354e1007633b44"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/gallowforge/holdfast/releases/download/v0.2.2/holdfast-linux-arm64"
      sha256 "5f20a1dc68b6fa225999beb91bc6ec7bca102bbfd82a068cb70429765e227cc0"
    end
    on_intel do
      url "https://github.com/gallowforge/holdfast/releases/download/v0.2.2/holdfast-linux-amd64"
      sha256 "44bbb0b2db46def82dbbdd9e137d0b06f947d3ae11213b250bd2008238496272"
    end
  end

  def install
    bin.install Dir["holdfast-*"].first => "holdfast"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/holdfast --version")
  end
end
