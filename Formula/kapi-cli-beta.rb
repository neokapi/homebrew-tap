class KapiCliBeta < Formula
  desc "Format-aware content engine — parse, edit and check any format"
  homepage "https://github.com/neokapi/neokapi"
  version "1.5.0-rc9"
  license "Apache-2.0"

  depends_on "neokapi/tap/kapi-pdfium"

  on_macos do
    depends_on macos: :ventura
    on_arm do
      url "https://github.com/neokapi/neokapi/releases/download/v1.5.0-rc9/kapi-cli_1.5.0-rc9_darwin_arm64.tar.gz"
      sha256 "a4ed2b78e019d3c4a61800374db6d0173c8f7caf1f7157d25b81898942bfc3ae"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/neokapi/neokapi/releases/download/v1.5.0-rc9/kapi-cli_1.5.0-rc9_linux_arm64.tar.gz"
      sha256 "6436d024fc27974f77e1fa572865b090ded64944073d5742b153a94108489069"
    end
    on_intel do
      url "https://github.com/neokapi/neokapi/releases/download/v1.5.0-rc9/kapi-cli_1.5.0-rc9_linux_amd64.tar.gz"
      sha256 "dfd8b483154ba8804b4b63eab30fc27b6c15ebd0ed1cc4bab3df26bc5e327d2a"
    end
  end

  conflicts_with "kapi-cli", because: "both install the kapi binary"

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
