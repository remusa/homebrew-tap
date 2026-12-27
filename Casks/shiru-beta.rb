cask("shiru-beta") do
  version("6.10.2-beta.7")
  sha256("bd275ce296059aa61aa728fcd510ac883de4e49eab3f3fb3d114ab9b08a5bfa6")

  url("https://github.com/RockinChaos/Shiru/releases/download/v#{version}/mac-Shiru-v#{version}.dmg")
  name("Shiru Beta")
  desc(
    " Prerelease (beta) builds of the personal anime library manager — same app as the stable shiru cask, tracking upstream's weekly prerelease channel instead of stable releases."
  )
  homepage("https://github.com/RockinChaos/Shiru")

  livecheck do
    url("https://github.com/RockinChaos/Shiru/releases")
    regex(/href=.*?\/tag\/v?(\d+(?:\.\d+)+(?:-beta\.\d+)?)/i)
    strategy(:github_prerelease)
  end

  conflicts_with cask: "shiru"

  app("Shiru.app")

  zap(
    trash: [
      "~/Library/Application Support/Shiru",
      "~/Library/Preferences/com.rockinchaos.shiru.plist"
    ]
  )

  caveats <<~EOS
    This is a prerelease build of Shiru. Expect unfinished features and
    occasional breakage; a beta may migrate your library data in ways a
    stable build cannot read back. Rollback: install the stable cask
    instead (brew install --cask remusa/tap/shiru).
  EOS
end
