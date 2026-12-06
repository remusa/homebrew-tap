# Keylight — unofficial macOS app for the NuPhy Air75 V3 (lighting, per-key
# painting, full remap, Hyper key highlights). Community project, not NuPhy.
# https://github.com/AmoabaKelvin/keylight
#
# Rust + system web view (no Electron), menu bar app, CLI included. Needs the
# keyboard over the USB cable — the 2.4G dongle and Bluetooth do not carry
# settings on the V3. Once written, the keyboard keeps them unplugged.
#
# No postflight: upstream ships an ad-hoc signed universal (x86_64+arm64) zip
# with a proper Info.plist and icon.icns, so there is nothing to patch or
# re-sign. It IS un-notarized (`spctl -a -vvv` => rejected), which Homebrew
# flags as "couldn't verify signer" — harmless, and the generic
# postActivation quarantine-strip loop in homelab/modules/darwin/homebrew.nix
# clears the attribute for every declared cask, so no per-cask block is needed.
#
# Self-update vs the pin: the app updates itself from its own Tauri manifest
# (Device > Updates or the menu bar), which moves the binary ahead of the cask
# while Caskroom still reports the pinned version — the same drift documented
# for navis. The cask stays pinned so `brew livecheck` keeps reporting upstream;
# bump with version + sha256 when it matters.
#
# Verify after a bump:
#   spctl -a -vvv /Applications/Keylight.app   # expect "rejected", adhoc
#   lipo -archs /Applications/Keylight.app/Contents/MacOS/keylight  # x86_64 arm64
cask("keylight") do
  version("0.4.1")
  sha256("5058d106f816411bd7581374d28b74920e4ff1a4318c39b4876c296db0642ee7")

  url("https://github.com/AmoabaKelvin/keylight/releases/download/v#{version}/Keylight-#{version}-universal.zip")

  name("Keylight")
  desc("Lighting, key painting and remapping for the NuPhy Air75 V3")
  homepage("https://github.com/AmoabaKelvin/keylight")

  livecheck do
    url("https://api.github.com/repos/AmoabaKelvin/keylight/releases/latest")
    strategy(:github_latest)
  end

  app("Keylight.app")

  caveats(<<~CAVEAT)
    Keylight is un-notarized upstream. If macOS blocks the first launch, either
    allow it once in System Settings > Privacy & Security, or clear the attribute:
      xattr -dr com.apple.quarantine /Applications/Keylight.app
  CAVEAT

  zap(
    trash: [
      "~/Library/Application Support/com.kelvinamoaba.keylight",
      "~/Library/Preferences/com.kelvinamoaba.keylight.plist",
      "~/Library/Caches/com.kelvinamoaba.keylight"
    ]
  )
end
