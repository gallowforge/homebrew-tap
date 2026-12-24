# Written by scripts/update-formulas.py from the tool's latest release.
# To change this file, change the script.
class Seaward < Formula
  desc "Which ports on a Linux server can be reached, and the rule that decides each"
  homepage "https://gallowforge.dev/seaward/"
  license "MIT"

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
