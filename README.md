# Homebrew tap for Jam SQL Studio

This tap installs [Jam SQL Studio](https://jamsql.com/) on macOS with [Homebrew](https://brew.sh/). Jam SQL Studio is a
desktop SQL IDE for SQL Server, PostgreSQL, MySQL and MariaDB, Oracle and SQLite; it also queries Azure Data Explorer
(Kusto) and browses Azure Storage.

The cask installs the same signed and notarized DMG that the website offers, in the build for your Mac (Apple Silicon
or Intel). It needs macOS 11 Big Sur or later.

## Install

```sh
brew install --cask jamsql/tap/jam-sql-studio
```

This adds the tap and installs the app into `/Applications`.

Since Homebrew 6, a tap outside the official ones has to be trusted before Homebrew loads anything from it. The
command above, with the full name, trusts this one cask and nothing else. If you add the tap first with
`brew tap jamsql/tap`, run `brew trust --cask jamsql/tap/jam-sql-studio` before `brew install --cask jam-sql-studio`.

If Jam SQL Studio is already in `/Applications` from the DMG, Homebrew stops with "there is already an App". Add
`--adopt` to take over the installed app when it is the version this tap lists, or `--force` to replace it. Your saved
connections and settings stay either way.

```sh
brew install --cask --adopt jamsql/tap/jam-sql-studio
```

## Upgrade

The app updates itself, so a plain `brew upgrade` leaves it alone. To install the version this tap currently lists
through Homebrew:

```sh
brew upgrade --cask --greedy jam-sql-studio
```

## Uninstall

```sh
brew uninstall --cask jam-sql-studio
```

This removes the app and keeps your saved connections and settings. To remove those as well, together with the logs,
the update caches, the `jam-sql` command-line tool the app copies to `~/.local/bin` and its pairing data in
`~/.jamsql`:

```sh
brew uninstall --cask --zap jam-sql-studio
```

## License

Jam SQL Studio is closed source. It is free for personal, non-commercial use; commercial use needs Pro, see
[pricing](https://jamsql.com/pricing/).

To download the DMG without Homebrew, go to <https://jamsql.com/download/mac/>.

## Problems

Write to [support@jamsql.com](mailto:support@jamsql.com) with the command you ran, its output and your macOS version.
There is no public issue tracker.

## Updating the cask

`scripts/update-cask.sh <version>` downloads both DMGs of a released version, writes `version` and the two `sha256`
values into `Casks/jam-sql-studio.rb` and prints the diff. Then check and commit:

```sh
brew trust --cask jamsql/tap/jam-sql-studio
brew style jamsql/tap
brew audit --cask --online jamsql/tap/jam-sql-studio
brew livecheck --cask jamsql/tap/jam-sql-studio
```

`brew trust` is needed once per machine; without it these commands refuse to load the cask. `brew audit` also needs
current Command Line Tools for Xcode.

`depends_on :macos` carries no minimum because the app's minimum (macOS 11, from the Electron runtime) is also the
oldest macOS Homebrew runs on. When a release raises `LSMinimumSystemVersion` above 11, set
`depends_on macos: :<release>` in the cask.
