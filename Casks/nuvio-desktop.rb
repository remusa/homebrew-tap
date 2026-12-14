cask("nuvio-desktop") do
  version("0.1.43-beta")

  on_arm do
    sha256("84da4b60d5efe86811d7b31c538a9c40e2665505cf21f525f040d5d6e966da2d")
    url("https://github.com/NuvioMedia/NuvioDesktop/releases/download/0.1.43-beta/Nuvio-macOS-arm64-0.1.43-beta.dmg")
  end

  on_intel do
    sha256("dd6fe566525c598742a2ba4a014cca88d07202f81c1213a4519601d5b92e6e72")
    url("https://github.com/NuvioMedia/NuvioDesktop/releases/download/0.1.43-beta/Nuvio-macOS-x86_64-0.1.43-beta.dmg")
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