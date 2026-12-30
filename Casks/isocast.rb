cask("isocast") do
  version("0.0.18")
  # Get via: curl -L [URL] | shasum -a 256
  sha256("b5e65b55375c2125c4966efdfe1322321609219adf0d49ab07b199ca354c2f26")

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
