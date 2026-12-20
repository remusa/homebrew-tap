cask("mornye") do
  version("5.5.5")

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
    sha256("b3c20c20ca01481a20ce9532ca7720db971a6707cdf6c0bd5dd077625e857787")
    url("https://github.com/mornyeapp/Mornye-Desktop/releases/download/v5.5.5/Mornye-v5.5.5-macos-arm64.dmg")
  end

  on_intel do
    sha256("e4c679498bf653559ac9317bc538da07b342531ecef017ac110f30c24a998715")
    url("https://github.com/mornyeapp/Mornye-Desktop/releases/download/v5.5.5/Mornye-v5.5.5-macos-x64.dmg")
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
