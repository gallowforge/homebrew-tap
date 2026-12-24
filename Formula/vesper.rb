# Written by scripts/update-formulas.py from the tool's latest release.
# To change this file, change the script.
class Vesper < Formula
  desc "Read-only dashboard for a Linux home server: services, backups and alerts"
  homepage "https://gallowforge.dev/vesper/"
  url "https://github.com/gallowforge/vesper/releases/download/v3.0.1/vesper-linux-amd64"
  sha256 "ee18ce0c71704b177ad5f01d820b759a5bd09ae63c7e8435921d2486ca92d014"
  license "MIT"

  bottle do
    root_url "https://github.com/gallowforge/homebrew-tap/releases/download/vesper-3.0.1"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "4c54d77dec197442328942d3a0a9801d1fa0b06768886afdfebfa1039c1980df"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "394e0d141c25a552f5e1cc9a199fa5b46b57423f5caeb41ab45210282bed72d9"
  end

  depends_on :linux

  on_linux do
    on_arm do
      url "https://github.com/gallowforge/vesper/releases/download/v3.0.1/vesper-linux-arm64"
      sha256 "5d49af97305a9869c71ba91f3359f25a4b6a5bfac259e7f4b5444e92236fdb6d"
    end
  end

  def install
    bin.install Dir["vesper-*"].first => "vesper"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/vesper --version")
  end
end
