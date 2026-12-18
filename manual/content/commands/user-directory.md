---
command_id: launch:user-directory
---

A macOS game launched from an application bundle without this option writes the player's files to the home directory's `Library/Application Support/siliconsun` folder. The [debug log](/using/debug-logging/) and [out-of-sync reports](/using/out-of-sync-reports/) go into a `Debug` folder in the directory. [Crash reports](/using/crash-reports/) still go into a folder beside the executable. [Game data](/using/game-data/) lists the files the directory receives.
