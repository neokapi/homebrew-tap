class BowrainCliBeta < Formula
  desc "Bowrain for kapi: your content, in context"
  homepage "https://github.com/neokapi/neokapi"
  version "1.5.1-rc1"
  license "Apache-2.0"

  depends_on "neokapi/tap/kapi-cli-beta"

  on_macos do
    depends_on macos: :ventura
    on_arm do
      url "https://github.com/neokapi/neokapi/releases/download/bowrain-v1.5.1-rc1/kapi-bowrain_1.5.1-rc1_darwin_arm64.tar.gz"
      sha256 "f51d0b10fd93d46e25953b81c71543d0ae2d5c5e1bf6ace9808aa1b9322c37e9"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/neokapi/neokapi/releases/download/bowrain-v1.5.1-rc1/kapi-bowrain_1.5.1-rc1_linux_arm64.tar.gz"
      sha256 "779c1071c86062d1ca9d89cb78cf2186b7ce3ffa7116d1d39c6670072d8e5e77"
    end
    on_intel do
      url "https://github.com/neokapi/neokapi/releases/download/bowrain-v1.5.1-rc1/kapi-bowrain_1.5.1-rc1_linux_amd64.tar.gz"
      sha256 "f1ab50ae86567377116a4fa863cdca7aaa1a2b3a7b5b7d92683ca10c9e2a383b"
    end
  end

  conflicts_with "bowrain-cli", because: "both install the bowrain plugin"

  # Plugin layout: kapi-bowrain binary + manifest.json, under a single `bowrain/`
  # top-level directory. Homebrew chdirs into that directory before `install`
  # runs, so the staged tree is flat — glob "*", not "bowrain/*" (which matches
  # nothing and installs an empty array). Install the whole tree under the keg's
  # own share/kapi/plugins/bowrain; Homebrew then links it to
  # HOMEBREW_PREFIX/share/kapi/plugins/bowrain, the shared kapi plugins root
  # `kapi` discovers. Installing into the keg (rather than symlinking into
  # HOMEBREW_PREFIX, which the install sandbox denies with EPERM because that
  # path belongs to another formula) keeps the install sandbox-safe and lets
  # `brew uninstall` clean up.
  def install
    (share/"kapi/plugins/bowrain").install Dir["*"]
  end

  # Absorb macOS Gatekeeper's one-time first-exec assessment of the plugin
  # binary at install time instead of stalling the first bowrain command.
  # Best-effort: a failure just means the first real exec pays it instead.
  post_install_steps do
    run "kapi/plugins/bowrain/kapi-bowrain", args: ["version"], base: :share, must_succeed: false
  end

  test do
    # The plugin binary reports the version it was built at; this also proves the
    # tree actually landed in the shared kapi plugins root rather than being a
    # silently-empty install.
    assert_match version.to_s,
      shell_output("#{share}/kapi/plugins/bowrain/kapi-bowrain version 2>&1")
  end
end
