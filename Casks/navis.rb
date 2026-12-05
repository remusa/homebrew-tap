# Navis - open-source music player for Navidrome / Subsonic / OpenSubsonic servers.
# https://github.com/Porthorion/Navis
#
# Why a cask and not a nixpkgs derivation: Navis is a Flutter desktop app whose
# audio backend is libmpv (media_kit), the same dependency that pushed Feishin
# out of the Nix closure in 2026-11 (mpv -> swift, ~40 GB to build on
# aarch64-darwin). The upstream DMG ships its own signed Mpv.framework, so
# downloading it keeps all of that out of the darwin rebuild path.
#
# No postflight: unlike Feishin, upstream's bundle is properly finished —
# Developer ID Application (BFBNSCVKXH), notarization ticket stapled, universal
# x86_64+arm64, AppIcon.icns present and referenced by CFBundleIconFile. Nothing
# to patch, nothing to re-sign. Verify after a bump with:
#   spctl -a -vvv /Applications/Navis.app   # expect "source=Notarized Developer ID"
#
# Self-update vs the pin: Navis updates itself from a signed release manifest,
# not Sparkle. Left on, the app replaces itself under /Applications while the
# cask still reports the old version — the same drift that made nuvio-desktop go
# stale. So the cask pins the version and the caveats tell you to switch update
# checks off; `brew livecheck` still reports upstream, and bumping stays a
# two-line edit (version + sha256).
#
# Bumping: change version + sha256. There is ONE macos asset (universal), so no
# arm64/intel pairing — verify-cask-shas.py needs the sha count to equal the
# asset-url count, and one of each is fine.
#   brew livecheck --cask remusa/tap/navis
#   shasum -a 256 navis-v<version>-macos.dmg
cask("navis") do
  version("1.5.3")
  sha256("1afdcff67d5e755fe0de792917166f431b108d55157e6bd918339606957d3782")

  url("https://github.com/Porthorion/Navis/releases/download/v#{version}/navis-v#{version}-macos.dmg")

  name("Navis")
  desc("Music player for Navidrome and other Subsonic servers")
  homepage("https://github.com/Porthorion/Navis")

  livecheck do
    url("https://api.github.com/repos/Porthorion/Navis/releases/latest")
    strategy(:github_latest)
  end

  app("Navis.app")

  uninstall(quit: "com.navis.app.navis")

  # Paths are path_provider defaults keyed on the bundle id: Navis keeps its
  # library database under Application Support (see database_location.dart
  # upstream), not Documents.
  zap(
    trash: [
      "~/Library/Application Support/com.navis.app.navis",
      "~/Library/Caches/com.navis.app.navis",
      "~/Library/Preferences/com.navis.app.navis.plist",
      "~/Library/Saved Application State/com.navis.app.navis.savedState"
    ]
  )

  caveats <<~EOS
    Navis updates itself from its own signed release manifest, which fights the
    version this cask pins. After the first launch, turn update checks off in
    Settings > Integrations (the "Updates" switch) and let `brew upgrade` own
    the version, or the app will drift ahead of what `brew list --versions`
    reports.

    Turning off "Online services" there makes Navis talk to your server only.
  EOS
end
