cask("openmessage") do
  version("0.3.1")

  sha256("18be4edd43fcdad42b657dee05622c73dddefcc6f4fe9a970736dbd6b64ab321")

  url("https://github.com/MaxGhenis/openmessage/releases/download/v#{version}/OpenMessage.dmg")
  name("OpenMessage")
  desc("Signal message identity manager")
  homepage("https://github.com/MaxGhenis/openmessage")

  app("OpenMessage.app")

  zap(trash: ["~/Library/Application Support/OpenMessage"])
end