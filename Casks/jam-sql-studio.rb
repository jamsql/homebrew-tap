cask "jam-sql-studio" do
  arch arm: "arm64", intel: "x64"

  version "1.5.12"
  sha256 arm:   "9a0bd40f26e890eaa47c19b8061fa7f960c22ff9755a615aa0407a0cdfbb55c6",
         intel: "835a08af5e124499f65a731da20fc0515a2b459fe522b2f92d21366adba07580"

  url "https://downloads.jamsql.com/downloads/JamSQLStudio-#{version}-mac-#{arch}.dmg"
  name "Jam SQL Studio"
  desc "SQL IDE for SQL Server, PostgreSQL, MySQL, Oracle and SQLite"
  homepage "https://jamsql.com/"

  livecheck do
    url "https://jamsql.com/updates/stable-mac.yml"
    strategy :electron_builder
  end

  auto_updates true
  depends_on :macos

  app "JamSQLStudio.app"

  zap trash: [
    "~/.jamsql",
    "~/.local/bin/jam-sql",
    "~/Library/Application Support/Jam SQL Studio",
    "~/Library/Caches/com.sql-studio.app.ShipIt",
    "~/Library/Caches/jam-sql-studio-updater",
    "~/Library/Logs/Jam SQL Studio",
    "~/Library/Preferences/com.sql-studio.app.plist",
    "~/Library/Saved Application State/com.sql-studio.app.savedState",
  ]
end
