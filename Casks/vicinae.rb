cask("vicinae") do
 version("0.31.2")
 sha256("845c0c40ca85c0c2327ee3d7eef669c8ce4e824b24c555bb21d0f1d8f1339820")
 url("https://github.com/vicinaehq/vicinae/releases/download/v#{version}/Vicinae.dmg")

 name("Vicinae")
 desc("A focused launcher for your desktop")
 homepage("https://vicinae.com")

 app("Vicinae.app")

 zap(
 trash: [
   "~/Library/Application Support/Vicinae",
   "~/Library/Preferences/com.vicinae.app.plist",
   "~/Library/Saved Application State/com.vicinae.app.savedState",
 ]
 )
end
