class BowrainCliBeta < Formula
  desc "Bowrain for kapi: your content, in context"
  homepage "https://github.com/neokapi/neokapi"
  version "1.5.0-rc12"
  license "Apache-2.0"

  depends_on "neokapi/tap/kapi-cli-beta"

  on_macos do
    depends_on macos: :ventura
    on_arm do
      url "https://github.com/neokapi/neokapi/releases/download/bowrain-v1.5.0-rc12/kapi-bowrain_1.5.0-rc12_darwin_arm64.tar.gz"
      sha256 "3702de41669e8dd6f06dad1c5b33aec1279f4a92f44e53587721b2a920414985"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/neokapi/neokapi/releases/download/bowrain-v1.5.0-rc12/kapi-bowrain_1.5.0-rc12_linux_arm64.tar.gz"
      sha256 "e49340ab4351f74cc111a7d1316a71b1b295fe0f4a2d9a95446d7c00384110dd"
    end
    on_intel do
      url "https://github.com/neokapi/neokapi/releases/download/bowrain-v1.5.0-rc12/kapi-bowrain_1.5.0-rc12_linux_amd64.tar.gz"
      sha256 "9fef2d9e1162ecabbfc57722dfd5fd6c8c1e160e3d8090e96f99ae08c296a61d"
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
