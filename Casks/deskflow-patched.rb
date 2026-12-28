# Deskflow (patched) — fork build of deskflow/deskflow adding a per-computer
# clipboard sharing toggle (upstream PR deskflow/deskflow#10496, request #10164).
# https://github.com/remusa/deskflow/releases/tag/v1.27.0.2
#
# Interim pin until upstream merges #10496 and ships a release containing it:
# then delete this cask and go back to deskflow/homebrew-tap deskflow.
# No livecheck either: same downgrade bait if it ever pointed upstream.
#
# UPDATING (automated): remusa/deskflow's sync-upstream.yml workflow daily
# replays the patch commit onto deskflow/deskflow master, builds the arm64
# DMG and cuts a release (v<upstream release>.<n>). update-casks.yml in this
# tap watches the FORK's releases (never upstream's — that is the downgrade
# trap above) and bumps version/sha/url here itself. Workflow-built assets
# are lowercase `deskflow-<version>-macos-arm64.dmg`; v1.27.0.1 was
# hand-built and its asset is capital-`Deskflow-…`, so the url below only
# becomes correct together with the first workflow-built version/sha bump.
#
# Build provenance: remusa/deskflow commit 517d38020 built on macOS arm64,
# bundled self-contained (Qt frameworks/plugins inside the app), ad-hoc signed,
# not notarized. Verified: ctest 31/31, manual two-machine clipboard test
# (opt-out blocks both directions, re-enable restores), standalone launch with
# no absolute-path library references.
#
# Conflicts with the upstream cask: both install Deskflow.app.
cask("deskflow-patched") do
  version("1.27.0.2")
  sha256("f490c0d9fe3fdcd56706973748d34e785427f3f838ddef7b991ae960cd61fd3e")

  url("https://github.com/remusa/deskflow/releases/download/v#{version}/deskflow-#{version}-macos-arm64.dmg")

  name("Deskflow (patched)")
  desc("Mouse and keyboard sharing with per-computer clipboard toggle")
  homepage("https://github.com/remusa/deskflow")

  conflicts_with(cask: "deskflow/homebrew-tap/deskflow")

  depends_on(macos: :monterey)

  app("Deskflow.app")

  caveats(<<~CAVEAT)
    Ad-hoc signed fork build, not notarized. If macOS blocks the first launch:
      xattr -dr com.apple.quarantine /Applications/Deskflow.app
    (nix-homebrew activation strips quarantine for declared casks automatically.)
  CAVEAT

  zap(
    trash: [
      "~/Library/Saved Application State/Deskflow.savedState",
      "~/Library/Application Support/Deskflow",
    ]
  )
end
