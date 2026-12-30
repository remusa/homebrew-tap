cask("aerion") do
  version("0.3.8")

  on_arm do
    sha256("88038cc138e29e87681a716867338e2807ee0a134eb07c7a40aac84c4f7a3b31")
    url("https://github.com/hkdb/aerion/releases/download/v0.3.8/Aerion-darwin-arm64.zip")
  end

  on_intel do
    sha256("46a0dbe3857140adaede229389f4bfaaf1ac2d95e21da70ec7d89d3c45f6cab7")
    url("https://github.com/hkdb/aerion/releases/download/v0.3.8/Aerion-darwin-amd64.zip")
  end

  name("Aerion")
  desc("Open source lightweight email client")
  homepage("https://github.com/hkdb/aerion")

  app("Aerion.app")

  zap(
    trash: [
      "~/Library/Application Support/Aerion",
      "~/Library/Preferences/com.hkdb.aerion.plist",
      "~/Library/Saved Application State/com.hkdb.aerion.savedState"
    ]
  )
end
