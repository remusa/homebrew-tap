cask("openmessage") do
  version("0.3.0")

  sha256("dd867ba497d4ac92c41b4bba4f1a8164c5294461426d80a34957648a02e59a10")

  url("https://github.com/MaxGhenis/openmessage/releases/download/v#{version}/OpenMessage.dmg")
  name("OpenMessage")
  desc("Signal message identity manager")
  homepage("https://github.com/MaxGhenis/openmessage")

  app("OpenMessage.app")

  zap(trash: ["~/Library/Application Support/OpenMessage"])
end