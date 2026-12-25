class BowrainCliBeta < Formula
  desc "Bowrain for kapi: your content, in context"
  homepage "https://github.com/neokapi/neokapi"
  version "1.5.0-rc13"
  license "Apache-2.0"

  depends_on "neokapi/tap/kapi-cli-beta"

  on_macos do
    depends_on macos: :ventura
    on_arm do
      url "https://github.com/neokapi/neokapi/releases/download/bowrain-v1.5.0-rc13/kapi-bowrain_1.5.0-rc13_darwin_arm64.tar.gz"
      sha256 "986ea32f137d5c465967734a6faaca6f9ee24e24aed77a1f9bf2f6b18d15fad7"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/neokapi/neokapi/releases/download/bowrain-v1.5.0-rc13/kapi-bowrain_1.5.0-rc13_linux_arm64.tar.gz"
      sha256 "ba8156f414f4468dc87216a2b30ee28dbdbb3caa234f17aa6f68657c527fe105"
    end
    on_intel do
      url "https://github.com/neokapi/neokapi/releases/download/bowrain-v1.5.0-rc13/kapi-bowrain_1.5.0-rc13_linux_amd64.tar.gz"
      sha256 "b3a84acb082c2d033d2c68adf0dfb0fa986168bda526d733aaa6815af9306b24"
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
