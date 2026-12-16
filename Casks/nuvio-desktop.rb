cask("nuvio-desktop") do
  version("0.1.44-beta")

  on_arm do
    sha256("b2b1481dfd2b413d9586e7b09799e15c167adefe62794cf31f6d40341a57040a")
    url("https://github.com/NuvioMedia/NuvioDesktop/releases/download/0.1.44-beta/Nuvio-macOS-arm64-0.1.44-beta.dmg")
  end

  on_intel do
    sha256("2dc99bdff8ce2669fa7ba8b8cf891ec619a76ef45861195ba3700357e979e680")
    url("https://github.com/NuvioMedia/NuvioDesktop/releases/download/0.1.44-beta/Nuvio-macOS-x86_64-0.1.44-beta.dmg")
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