cask("launchy") do
  version("2026.10.0")
  sha256("c236847b445e63af5e6f492a6e0a6b0967aff38ae28ab3a73285b52dd8c26691")

  url(
    "https://github.com/Punshnut/macos-launchy/releases/download/v#{version}/Launchy.dmg",
    verified: "github.com/Punshnut/macos-launchy/"
  )

  name("Launchy")
  desc("Free open-source Launchpad alternative for macOS")
  homepage("https://github.com/Punshnut/macos-launchy")

  livecheck do
    url("https://api.github.com/repos/Punshnut/macos-launchy/releases/latest")
    strategy(:github_latest)
  end

  app("Launchy.app")
end