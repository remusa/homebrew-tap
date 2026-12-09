cask("nuvio-desktop") do
  version("0.1.42-alpha")

  on_arm do
    sha256("f8fc3e684bcc2c2fb03228b21bf7970143a50f80c9fd1df5ea90264b1508e85f")
    url("https://github.com/NuvioMedia/NuvioDesktop/releases/download/0.1.42-alpha/Nuvio-macOS-arm64-0.1.42-alpha.dmg")
  end

  on_intel do
    sha256("ee8e51fea11b9dd6d6f1ce51577452530817bfa84af28aadba6678bbecce778d")
    url("https://github.com/NuvioMedia/NuvioDesktop/releases/download/0.1.42-alpha/Nuvio-macOS-x86_64-0.1.42-alpha.dmg")
  end

  name("Nuvio")
  desc("Desktop client for browsing and streaming media (alpha)")
  homepage("https://github.com/NuvioMedia/NuvioDesktop")

  livecheck do
    url("https://api.github.com/repos/NuvioMedia/NuvioDesktop/releases/latest")
    strategy(:github_latest)
  end

  # NOTE: As of 0.1.22-alpha, macOS builds are unsigned and not notarized.
  # Users may need to right-click the app in /Applications and choose Open
  # the first time, then approve in System Settings → Privacy & Security.
  app("Nuvio.app")
end