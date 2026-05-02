# Jellyfin Smart Launcher

A lightweight, invisible AutoHotkey utility that acts as a smart shortcut for the Jellyfin Desktop client. It automatically locates your installation, launches the app, and forces it into a seamless borderless fullscreen mode.

## Features
* **Zero Configuration:** Automatically scans standard installation paths and the Windows Registry to find your Jellyfin executable (`jellyfin-desktop.exe` or `JellyfinMediaPlayer.exe`).
* **Invisible Persistence:** Saves your executable path to the `HKEY_CURRENT_USER` registry hive. It never clutters your folders with `.ini` or config files.
* **Smart Fallback:** If you have a portable or custom installation, it prompts you to locate the `.exe` manually via a standard Windows file browser, and remembers it for next time.
* **True Fullscreen:** Strips away the Windows title bar and borders, resizing the player to perfectly fit your primary monitor.

## Download and Usage

If you just want to use the launcher and don't want to mess with code:
1. Go to the **[Releases](../../releases)** page on the right.
2. Download the latest `JellyfinSmartLauncher.exe`.
3. Place it anywhere on your computer (you can pin it to your taskbar or replace your desktop shortcut).
4. Run it!

*Tip: You can right-click the `.exe`, go to Properties > Shortcut > Change Icon, and select your original Jellyfin executable to give it the official icon.*

## For Developers (Compiling from Source)

If you prefer to compile the script yourself or modify the code:
1. Download and install [AutoHotkey v2](https://www.autohotkey.com/).
2. Clone this repository or download `JellyfinSmartLauncher.ahk`.
3. Right-click the `.ahk` file and select **Compile script** to generate your own executable.

## How to Reset
If you ever move your Jellyfin installation to a new drive, the launcher will automatically detect the old path is dead and ask you to find it again. 

If you ever need to manually force a reset, open the Windows Registry Editor (`regedit`), navigate to `Computer\HKEY_CURRENT_USER\Software\`, and delete the `JellyfinSmartLauncher` folder.