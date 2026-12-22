# Darkline - free, native PDF reader and editor.
# https://github.com/anomalyco/darkline
#
# Why a cask rather than the Nix flake: upstream ships a signed universal DMG
# per release, while its flake builds the Rust app from source with fat LTO
# (15-40 min, no binary cache). The cask installs the same bundle in seconds
# and `brew upgrade` follows upstream releases.
#
# Bumping: change version + sha256 from the universal DMG release asset.
#   brew livecheck --cask remusa/tap/darkline   # what upstream has
#   shasum -a 256 Darkline-<version>-macos-universal.dmg
cask("darkline") do
  version("1.5.3")
  sha256("b4dc8c038cfb5896d1c993f066024129819937819b9d7eaf74a8f07644da2d14")

  url("https://github.com/anomalyco/darkline/releases/download/v#{version}/Darkline-#{version}-macos-universal.dmg")
  name("Darkline")
  desc("Free, native PDF reader and editor")
  homepage("https://anoma.ly/darkline/")

  livecheck do
    url("https://api.github.com/repos/anomalyco/darkline/releases/latest")
    strategy(:github_latest)
  end

  depends_on macos: ">= :ventura"

  app("Darkline.app")

  uninstall(quit: "anomaly.darkline")

  zap(
    trash: [
      "~/Library/Application Support/anomaly.darkline",
      "~/Library/Caches/anomaly.darkline",
      "~/Library/Preferences/anomaly.darkline.plist",
      "~/Library/Saved Application State/anomaly.darkline.savedState"
    ]
  )
end
