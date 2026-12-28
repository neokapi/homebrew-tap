class KapiCliBeta < Formula
  desc "Command-line kapi: neokapi on your machine"
  homepage "https://github.com/neokapi/neokapi"
  version "1.6.0-rc1"
  license "Apache-2.0"

  depends_on "neokapi/tap/kapi-pdfium"

  on_macos do
    depends_on macos: :ventura
    on_arm do
      url "https://github.com/neokapi/neokapi/releases/download/v1.6.0-rc1/kapi-cli_1.6.0-rc1_darwin_arm64.tar.gz"
      sha256 "9333bf9d7b361f9b7ea23b53e88be089300f8c6bab6557fc0e0bd872e24c8aa8"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/neokapi/neokapi/releases/download/v1.6.0-rc1/kapi-cli_1.6.0-rc1_linux_arm64.tar.gz"
      sha256 "9571c4577286f8edd58b59bbd4461243ff9fb5c500dc5a05fbdeb881fb6e21a0"
    end
    on_intel do
      url "https://github.com/neokapi/neokapi/releases/download/v1.6.0-rc1/kapi-cli_1.6.0-rc1_linux_amd64.tar.gz"
      sha256 "285b5cf81a63e5a0bb76f2c1c39ada3e52f8bc9da8b5528f3d01b106cb668be3"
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
