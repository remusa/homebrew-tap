cask("aerion") do
  version("0.3.7")

  on_arm do
    sha256("a6525315d257b76709f6b36970f60030a3936dcf224004697c94148c181106ab")
    url("https://github.com/hkdb/aerion/releases/download/v0.3.7/Aerion-darwin-arm64.zip")
  end

  on_intel do
    sha256("49725b37f0a63359697529e27e62da262920ac7ad0629cdb7b85c1c47c20caa4")
    url("https://github.com/hkdb/aerion/releases/download/v0.3.7/Aerion-darwin-amd64.zip")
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
