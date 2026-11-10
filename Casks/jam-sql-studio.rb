cask "jam-sql-studio" do
  arch arm: "arm64", intel: "x64"

  version "1.5.10"
  sha256 arm:   "764a6017298d779cc885c474cf1eda3a3ecd06671d58550e7b069a9d19a0fd2f",
         intel: "dfed1e7b16ea98732230d94b342c22931598b71c93f2bece4e72b37481c8ef4d"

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
