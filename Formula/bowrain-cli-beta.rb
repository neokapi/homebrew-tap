class BowrainCliBeta < Formula
  desc "Bowrain for kapi: your content, in context"
  homepage "https://github.com/neokapi/neokapi"
  version "1.6.0"
  license "Apache-2.0"

  depends_on "neokapi/tap/kapi-cli-beta"

  on_macos do
    depends_on macos: :ventura
    on_arm do
      url "https://github.com/neokapi/neokapi/releases/download/bowrain-v1.6.0/kapi-bowrain_1.6.0_darwin_arm64.tar.gz"
      sha256 "08f62318d9f52992c1bf98a6d1a6ea6d4ac97fdfb91b6a7a900b5d33a5f0c0f0"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/neokapi/neokapi/releases/download/bowrain-v1.6.0/kapi-bowrain_1.6.0_linux_arm64.tar.gz"
      sha256 "14e05f6591541d8e54e181449fc8fba8fb00d3d5e1a14109717268c0eb074f7d"
    end
    on_intel do
      url "https://github.com/neokapi/neokapi/releases/download/bowrain-v1.6.0/kapi-bowrain_1.6.0_linux_amd64.tar.gz"
      sha256 "a93655a9c31e622dcf7b0c6396c6c49f8a52a2e7f530426ff471d8f8d7ca4093"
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
