cask("orcaslicer") do
  version("2.5.4")
  sha256("f66f3cc9879bdbc829a813a7e7890c62b163a28606b17742aa93426630cc7c64")

  url("https://github.com/OrcaSlicer/OrcaSlicer/releases/download/v#{version}/OrcaSlicer_Mac_universal_V#{version}.dmg")
  name("Orca Slicer")
  desc("G-code generator for 3D printers")
  homepage("https://github.com/OrcaSlicer/OrcaSlicer")

  livecheck do
    url("https://api.github.com/repos/OrcaSlicer/OrcaSlicer/releases/latest")
    strategy(:github_latest)
  end

  app("OrcaSlicer.app")

  zap(
    trash: [
      "~/Library/Application Support/OrcaSlicer",
      "~/Library/Caches/com.softfever3d.orca-slicer",
      "~/Library/HTTPStorages/com.softfever3d.orcaslicer.binarycookies",
      "~/Library/Preferences/com.orcaslicer.OrcaSlicer.plist",
      "~/Library/Preferences/com.softfever3d.orca-slicer.plist",
      "~/Library/Saved Application State/com.softfever3d.orca-slicer.savedState",
      "~/Library/WebKit/com.softfever3d.orca-slicer"
    ]
  )
end
