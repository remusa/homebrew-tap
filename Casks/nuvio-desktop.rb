cask("nuvio-desktop") do
  version("0.1.45-beta")

  on_arm do
    sha256("6348276e2c3e82c3c893469f8aa75342cbd0845e26829f22694996003dc30226")
    url("https://github.com/NuvioMedia/NuvioDesktop/releases/download/0.1.45-beta/Nuvio-macOS-arm64-0.1.45-beta.dmg")
  end

  on_intel do
    sha256("abe8ee0f0b33ef693b2743758cbdd7d3c1345e4dba33836d3c7d06a77e5c9858")
    url("https://github.com/NuvioMedia/NuvioDesktop/releases/download/0.1.45-beta/Nuvio-macOS-x86_64-0.1.45-beta.dmg")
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