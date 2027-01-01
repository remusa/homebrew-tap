# Izuru — Pomodoro timer in Blood backed by a self-hosted Kan board.
# https://github.com/remusa/izuru
#
# The release tarball carries Izuru.app (built + ad-hoc signed in GHA via
# scripts/make-app.sh): a bundle id is required for macOS local
# notifications to deliver, and it gives a Dock/Launchpad presence. It is
# ad-hoc signed (no Developer
# ID): on the homelab darwin hosts that is fine; a manual
# `brew install --cask remusa/tap/izuru` elsewhere may need
# `xattr -dr com.apple.quarantine /Applications/Izuru.app` on first run.
#
# Config lives at ~/.config/izuru/config.txt (base_url + api_key + timer
# durations, mode 0600) or via the KAN_API_TOKEN env var. Needs a Kan
# instance (https://github.com/kanbn/kan) and an API key from it.
# Apple silicon only (Blood macOS arm64 build), macOS 15+ per Blood.
cask("izuru") do
  version("0.1.6")
  # Get via: curl -L [URL] | shasum -a 256
  sha256("9596a23be648ea3a00aca2e15a171212f48458d355e3276230c3d8f5d2bb5ab5")

  url("https://github.com/remusa/izuru/releases/download/v#{version}/izuru-#{version}-macos-arm64.tar.gz")
  name("Izuru")
  desc("Pomodoro timer in Blood backed by Kan (spike, macOS arm64)")
  homepage("https://github.com/remusa/izuru")

  livecheck do
    url("https://api.github.com/repos/remusa/izuru/releases/latest")
    strategy(:github_latest)
  end

  depends_on arch: :arm64
  depends_on macos: :sequoia

  app "Izuru.app"

  zap(
    trash: [
      "~/.config/izuru"
    ]
  )

  caveats <<~EOS
    izuru is a spike-slice app (see SPIKE_REPORT.md in the repo): it needs
    a Kan instance + API key configured at ~/.config/izuru/config.txt
    (or KAN_API_TOKEN in the environment) before the board picker works.

    Unsigned binary: if Gatekeeper blocks the first launch after a manual
    brew install, run: xattr -dr com.apple.quarantine /Applications/Izuru.app
  EOS
end
