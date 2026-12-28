class KapiCli < Formula
  desc "Command-line kapi: neokapi on your machine"
  homepage "https://github.com/neokapi/neokapi"
  version "1.6.0"
  license "Apache-2.0"

  depends_on "neokapi/tap/kapi-pdfium"

  on_macos do
    depends_on macos: :ventura
    on_arm do
      url "https://github.com/neokapi/neokapi/releases/download/v1.6.0/kapi-cli_1.6.0_darwin_arm64.tar.gz"
      sha256 "4d2cb6529f502fa606c64a3127d953e56abe42460d27c03631800f535a1ce0da"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/neokapi/neokapi/releases/download/v1.6.0/kapi-cli_1.6.0_linux_arm64.tar.gz"
      sha256 "1431cd9ab798e50094452a55b8149b0d345a12a6f2cd2248f758ae1c39b0191e"
    end
    on_intel do
      url "https://github.com/neokapi/neokapi/releases/download/v1.6.0/kapi-cli_1.6.0_linux_amd64.tar.gz"
      sha256 "a32491a6c322045da779db7a36a8bb5034555b11bc6c00395899c9f5d451eb92"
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
