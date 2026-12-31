# Izuru — Pomodoro timer in Blood backed by a self-hosted Kan board.
# https://github.com/remusa/izuru
#
# Why a bare binary: izuru is a spike-slice Blood app with no .app bundle
# yet, so the release asset is the Mach-O binary in a tarball and the cask
# installs it as a `binary` artifact. It is ad-hoc unsigned (no Developer
# ID): on the homelab darwin hosts that is fine; a manual
# `brew install --cask remusa/tap/izuru` elsewhere may need
# `xattr -d com.apple.quarantine $(brew --prefix)/bin/izuru` on first run.
#
# Config lives at ~/.config/izuru/config.txt (base_url + api_key + timer
# durations, mode 0600) or via the KAN_API_TOKEN env var. Needs a Kan
# instance (https://github.com/kanbn/kan) and an API key from it.
# Apple silicon only (Blood macOS arm64 build), macOS 15+ per Blood.
cask("izuru") do
  version("0.1.1")
  # Get via: curl -L [URL] | shasum -a 256
  sha256("6e09004f21d4e7348032069e40b4b61c20415066bc50d2baa5fefb0b63944a01")

  url("https://github.com/remusa/izuru/releases/download/v#{version}/izuru-#{version}-macos-arm64.tar.gz")
  name("Izuru")
  desc("Pomodoro timer in Blood backed by Kan (spike, macOS arm64)")
  homepage("https://github.com/remusa/izuru")

  livecheck do
    url("https://api.github.com/repos/remusa/izuru/releases/latest")
    strategy(:github_latest)
  end

  depends_on arch: :arm64
  depends_on macos: ">= :sequoia"

  binary "izuru"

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
    brew install, run: xattr -d com.apple.quarantine $(brew --prefix)/bin/izuru
  EOS
end
