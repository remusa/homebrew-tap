cask("mornye") do
  version("5.6.1")

  # ORDER IS LOAD-BEARING: arm64 block first, intel second. verify-cask-shas.py pairs the
  # Nth sha256 with the Nth asset url positionally, and update-casks.yml feeds it
  # --sha (arm64) then --sha-intel, so an intel-first file writes each architecture's hash
  # into the other block and brew then fails every upgrade with "reports different checksum".
  #
  # Rewritten 2026-12-06 from a single `Mornye-v#{version}-macos-universal.dmg`: upstream
  # stopped publishing a universal DMG and ships macos-arm64 / macos-x64 instead. The nightly
  # bump job moved version to 5.5.1, hashed the 404 body of the dead universal url (curl
  # without -f) and reported "sha256 ok", so the pin looked healthy while brew failed with
  # "Download failed for mornye" on every run.
  on_arm do
    # Get via: curl -L <url> | shasum -a 256
    sha256("99825f05430334784f9908a18132025c749cad90c0b9f37ab0926316f091d3d7")
    url("https://github.com/mornyeapp/Mornye-Desktop/releases/download/v5.6.1/Mornye-v5.6.1-macos-arm64.dmg")
  end

  on_intel do
    sha256("5778ed32120fc35b698c29a0979233b2480f6729c86004cc086512a0da62a354")
    url("https://github.com/mornyeapp/Mornye-Desktop/releases/download/v5.6.1/Mornye-v5.6.1-macos-x64.dmg")
  end

  name("Mornye")
  desc("Desktop music player for your personal library")
  homepage("https://github.com/mornyeapp/Mornye-Desktop")

  livecheck do
    url("https://api.github.com/repos/mornyeapp/Mornye-Desktop/releases/latest")
    strategy(:github_latest)
  end

  app("Mornye.app")
end
