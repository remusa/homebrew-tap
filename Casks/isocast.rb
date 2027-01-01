cask("isocast") do
  version("0.0.19")
  # Get via: curl -L [URL] | shasum -a 256
  sha256("fd4f79f87484a3ffafa4d4c0fc7b1bacd1543f6a34037eae4e66badecdbb2d8a")

  # Apple silicon only upstream (arm64 DMG, macOS 14+); no universal build,
  # so no on_arm/on_intel split and no intel fallback to declare.
  url("https://github.com/anomalyco/isocast/releases/download/v#{version}/Isocast-#{version}-arm64.dmg")
  name("Isocast")
  desc("Free, open-source OBS alternative for Mac — ISO recording, CLI and MCP control")
  homepage("https://github.com/anomalyco/isocast")

  livecheck do
    url("https://api.github.com/repos/anomalyco/isocast/releases/latest")
    strategy(:github_latest)
  end

  # Bundle id is dev.isocast.release (checked 2026-12-22 from the 0.0.12 DMG).
  # The darwin hosts strip com.apple.quarantine for every declared cask, so no
  # postflight is needed here.
  app("Isocast.app")

  zap(
    trash: [
      "~/Library/Application Support/dev.isocast.release",
      "~/Library/Preferences/dev.isocast.release.plist",
      "~/Library/Caches/dev.isocast.release"
    ]
  )
end
