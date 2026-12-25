# Graft — GitHub Desktop rebuilt 1:1 in Rust with Rune.
# https://github.com/anomalyco/graft (this cask pins the remusa/graft fork)
#
# Why a fork cask: upstream publishes no releases (four commits and a
# clippy-only CI as of 2026-12-02), so there is no upstream asset to pin.
# remusa/graft is the release producer — its scheduled workflow merges
# anomalyco/main, builds --locked, packages Graft.app, smoke-tests a
# launch, and publishes Graft-<version>-macos-arm64.zip. The version is
# git-describe shaped (0.1.0-<shortsha of HEAD built>) because upstream's
# Cargo version is still frozen at 0.1.0; every upstream commit therefore
# still produces a new cask version via the tap's update-casks job, which
# tracks remusa/graft's latest release (see the matrix entry).
#
# Signing: ad-hoc (`codesign -s -`), NOT notarized — there is no
# Developer ID. On the homelab darwin hosts the generic postActivation
# loop in modules/darwin/homebrew.nix strips com.apple.quarantine for
# every declared cask, so no postflight is needed there. A manual
# `brew install --cask remusa/tap/graft` elsewhere re-adds quarantine:
# clear it with `xattr -dr com.apple.quarantine /Applications/Graft.app`.
#
# Apple silicon only (the fork builds arm64 only), so no
# on_arm/on_intel split and no intel fallback to declare.
#
# Bundle id is ly.anoma.graft (rune::set_app_id in upstream main.rs,
# verified in the packaged Info.plist). App data lives in
# ~/Library/Application Support/graft (crates/git-core/src/persist.rs) —
# keyed on the app name, not the bundle id.
cask("graft") do
  version("0.1.0-a1703e88")
  # Get via: curl -L [URL] | shasum -a 256
  sha256("1ce63cab9502a7761e661df11637f1a1b1efad4e29c3b73d8443a59e301f8946")

  url("https://github.com/remusa/graft/releases/download/v#{version}/Graft-#{version}-macos-arm64.zip")
  name("Graft")
  desc("GitHub Desktop rebuilt 1:1 in Rust with Rune (fork build, macOS arm64)")
  homepage("https://github.com/anomalyco/graft")

  livecheck do
    url("https://api.github.com/repos/remusa/graft/releases/latest")
    strategy(:github_latest)
  end

  depends_on arch: :arm64

  app("Graft.app")

  uninstall(quit: "ly.anoma.graft")

  zap(
    trash: [
      "~/Library/Application Support/graft"
    ]
  )

  caveats <<~EOS
    Graft here is an unofficial fork build (remusa/graft), ad-hoc signed
    and not notarized. Upstream anomalyco/graft describes itself as an
    unpolished experiment — expect crashes and missing features.

    If Gatekeeper blocks the first launch after a manual brew install,
    run: xattr -dr com.apple.quarantine /Applications/Graft.app
  EOS
end
