class KapiCliBeta < Formula
  desc "Command-line kapi: neokapi on your machine"
  homepage "https://github.com/neokapi/neokapi"
  version "1.5.0-rc11"
  license "Apache-2.0"

  depends_on "neokapi/tap/kapi-pdfium"

  on_macos do
    depends_on macos: :ventura
    on_arm do
      url "https://github.com/neokapi/neokapi/releases/download/v1.5.0-rc11/kapi-cli_1.5.0-rc11_darwin_arm64.tar.gz"
      sha256 "2fd48da118929c948463a68d3197439549220c2e281463ccbde5bbc1f2645508"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/neokapi/neokapi/releases/download/v1.5.0-rc11/kapi-cli_1.5.0-rc11_linux_arm64.tar.gz"
      sha256 "3b19cc1d1a24b0995376305907b6f692d9e51b0ed95598f07d1d7fca6cae230c"
    end
    on_intel do
      url "https://github.com/neokapi/neokapi/releases/download/v1.5.0-rc11/kapi-cli_1.5.0-rc11_linux_amd64.tar.gz"
      sha256 "ffe132e38c4871afc74be21dc01842856718b069369cf5fc0b6e167a5c9bea5a"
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
