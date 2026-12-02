cask "inputlock" do
  version :latest
  sha256 :no_check

  url "https://github.com/anandrajaram21/InputLock/releases/latest/download/InputLock.zip"
  name "InputLock"
  desc "Menu bar app that keeps your sound input locked to the mic you choose"
  homepage "https://github.com/anandrajaram21/InputLock"

  depends_on macos: ">= :ventura"

  app "InputLock.app"

  # The app is not notarized; clear the quarantine flag so it opens normally.
  postflight do
    system_command "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "#{appdir}/InputLock.app"]
  end

  uninstall quit: "io.github.inputlock"

  zap trash: "~/Library/Preferences/io.github.inputlock.plist"
end
