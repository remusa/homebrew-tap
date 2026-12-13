cask("voidlink") do
  version("1.0.1")
  # Get via: curl -L [URL] | shasum -a 256
  sha256("4a6dce2a89c70f188b5060196740cd28528626effdca7d86fdbfd3003f78b269")

  url("https://github.com/remusa/VoidLink/releases/download/voidlink-macos-#{version}/VoidLink-#{version}-macos-arm64.zip")
  name("VoidLink")
  desc("Touch-oriented, controller-friendly game streaming client (Moonlight fork) — unofficial Mac Catalyst build (arm64)")
  homepage("https://github.com/remusa/VoidLink")

  livecheck do
    url("https://github.com/remusa/VoidLink/releases/latest")
    strategy(:github_latest) do |json|
      json["tag_name"]&.sub(/^voidlink-macos-/, "")
    end
  end

  depends_on arch: :arm64

  app("VoidLink.app")

  zap(
    trash: [
      "~/Library/Application Support/VoidLink",
      "~/Library/Application Support/com.voidlink.tf.iOS",
      "~/Library/Containers/com.voidlink.tf.iOS",
      "~/Library/Preferences/com.voidlink.tf.iOS.plist"
    ]
  )
end
