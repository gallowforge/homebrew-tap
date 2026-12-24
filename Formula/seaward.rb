# Written by scripts/update-formulas.py from the tool's latest release.
# To change this file, change the script.
class Seaward < Formula
  desc "Which ports on a Linux server can be reached, and the rule that decides each"
  homepage "https://gallowforge.dev/seaward/"
  license "MIT"

  bottle do
    root_url "https://github.com/gallowforge/homebrew-tap/releases/download/seaward-0.1.2"
    sha256 cellar: :any_skip_relocation, arm64_big_sur: "a1f82b857d20551da2d784c7f4e9e3867ca6ae9e1e1cf80fc1b8c5fa98dd32e0"
    sha256 cellar: :any_skip_relocation, big_sur:       "6d616e471383847df3841d36a92282338b5aa86df470e69fc3530d6bef1a5350"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "8e98f7db759e1db1ab0df5c84e5f1c8aa5f20d47cb06da93ef33cc8e306c754e"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "259ed05342152b6623053079e17c237855f218fcecf8acadd8d5886835db1bfb"
  end

  on_macos do
    on_arm do
      url "https://github.com/gallowforge/seaward/releases/download/v0.1.2/seaward-darwin-arm64"
      sha256 "e96781002ee6068007a63544f9cd4f3619e47725d4064d46c4aee1c938c9715c"
    end
    on_intel do
      url "https://github.com/gallowforge/seaward/releases/download/v0.1.2/seaward-darwin-amd64"
      sha256 "45e225f26725ee64a9eacf3c1d6358cc0334f06c67f10f6a0082548834b5bbbf"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/gallowforge/seaward/releases/download/v0.1.2/seaward-linux-arm64"
      sha256 "dc7f5fa66e48291369755a132a615c1aa41a5fbde748fde11169406db017a4c2"
    end
    on_intel do
      url "https://github.com/gallowforge/seaward/releases/download/v0.1.2/seaward-linux-amd64"
      sha256 "4ec9db0d32a8cd49f9bafe7c963a84e4a93fe817ddd1ffaac6de5678505bb990"
    end
  end

  def install
    bin.install Dir["seaward-*"].first => "seaward"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/seaward --version")
  end
end
