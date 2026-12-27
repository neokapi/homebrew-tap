class KapiCli < Formula
  desc "Command-line kapi: neokapi on your machine"
  homepage "https://github.com/neokapi/neokapi"
  version "1.5.1"
  license "Apache-2.0"

  depends_on "neokapi/tap/kapi-pdfium"

  on_macos do
    depends_on macos: :ventura
    on_arm do
      url "https://github.com/neokapi/neokapi/releases/download/v1.5.1/kapi-cli_1.5.1_darwin_arm64.tar.gz"
      sha256 "c15ecb29dece27012e146800c74940980ed433fc2f13491436d146853861b263"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/neokapi/neokapi/releases/download/v1.5.1/kapi-cli_1.5.1_linux_arm64.tar.gz"
      sha256 "4c07f997a841f19823bd228a45c099a81f358330e333a202bee80e3b3ef84439"
    end
    on_intel do
      url "https://github.com/neokapi/neokapi/releases/download/v1.5.1/kapi-cli_1.5.1_linux_amd64.tar.gz"
      sha256 "c61f264e9da74b3e4ac5b17967573527ca305f0adf6313a2cdd178401f666d7e"
    end
  end

  conflicts_with "kapi-cli-beta", because: "both install the kapi binary"

  # Install kapi plus its multi-call toolbox aliases. kgrep / ksed / kcat /
  # kconv / kdiff are symlinks to the kapi binary, which dispatches on its
  # invocation name (busybox-style) — no extra binaries, no extra download size.
  def install
    bin.install "kapi"
    bin.install_symlink bin/"kapi" => "kgrep"
    bin.install_symlink bin/"kapi" => "ksed"
    bin.install_symlink bin/"kapi" => "kcat"
    bin.install_symlink bin/"kapi" => "kconv"
    bin.install_symlink bin/"kapi" => "kdiff"
  end

  # First exec of a newly installed binary pays macOS Gatekeeper's one-time
  # assessment (an XProtect scan proportional to binary size plus an online
  # notarization lookup — 1-3s for kapi). Absorb it at install time so the
  # user's first `kapi` command starts fast. `--version` exits before touching
  # any user config or project state; elsewhere this is a harmless ~20ms no-op.
  # Best-effort: a failure means the first real exec pays the assessment.
  post_install_steps do
    run "kapi", args: ["--version"], base: :bin, must_succeed: false
  end

  test do
    system "#{bin}/kapi", "version"
    assert_match "grep", shell_output("#{bin}/kgrep --help 2>&1")
    assert_match "diff", shell_output("#{bin}/kdiff --help 2>&1")
  end
end
