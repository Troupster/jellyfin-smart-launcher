#Requires AutoHotkey v2.0
#SingleInstance Force

AppPath := ""

; Attempt to read the saved path from the Windows Registry
try {
    AppPath := RegRead("HKCU\Software\JellyfinSmartLauncher", "ExecutablePath")
}

; If a path was saved, but the file no longer exists there, wipe it so we can search again
if (AppPath != "" && !FileExist(AppPath)) {
    AppPath := ""
    try RegDelete("HKCU\Software\JellyfinSmartLauncher", "ExecutablePath") ; Clear the dead registry key
}

; --- 1. Locate and Save the Path (First Time Setup) ---
if (AppPath == "") {
    AppPath := GetJellyfinPath()

    ; If a path was found automatically, ask the user to confirm it
    if (AppPath != "") {
        Result := MsgBox("Jellyfin detected at:`n" AppPath "`n`nIs this the correct executable?", "Confirm Jellyfin Path", "YesNo Icon?")
        
        if (Result == "No") {
            AppPath := "" ; Clear the path so it triggers the manual selection below
        }
    }

    ; If no path was found, or the user rejected the detected path, prompt them to browse
    if (AppPath == "") {
        AppPath := FileSelect(3, , "Locate the Jellyfin Executable", "Executables (*.exe)")
        
        ; If the user cancels the file selection, exit the script gracefully
        if (AppPath == "") {
            MsgBox("No executable selected. Exiting launcher.", "Launch Cancelled", "Icon!")
            ExitApp()
        }
    }
    
    ; Save the confirmed/selected path silently to the Registry for all future launches
    RegWrite(AppPath, "REG_SZ", "HKCU\Software\JellyfinSmartLauncher", "ExecutablePath")
}


; --- 2. Dynamic Window Title ---

; Extract just the file name (e.g., "jellyfin-desktop.exe") from the full path
SplitPath(AppPath, &ExeName)
WinTitle := "ahk_exe " ExeName


; --- 3. Launch & Fullscreen Logic ---

; Launch Jellyfin
Run('"' AppPath '"')

; Wait up to 15 seconds for the window to appear
if WinWait(WinTitle, , 15) {
    
    ; Give the app a fraction of a second to render its UI before altering it
    Sleep(500) 
    
    WinActivate(WinTitle)
    
    ; Remove the title bar and sizing borders
    WinSetStyle("-0xC40000", WinTitle)
    
    ; Move and resize to perfectly fill the primary monitor
    WinMove(0, 0, A_ScreenWidth, A_ScreenHeight, WinTitle)
    
} else {
    MsgBox("Jellyfin took too long to open, or the window wasn't detected.", "Timeout", "Icon!")
}

; Close the AutoHotkey script
ExitApp()


; --- Helper Function to Auto-Detect the Installation Path ---
GetJellyfinPath() {
    LocalAppData := EnvGet("LocalAppData")

    ; Array of standard install locations for v2.0 and legacy versions
    PathsToCheck := [
        ; v2.0 Paths (jellyfin-desktop)
        A_ProgramFiles "\Jellyfin\Jellyfin Desktop\jellyfin-desktop.exe",
        A_ProgramFiles " (x86)\Jellyfin\Jellyfin Desktop\jellyfin-desktop.exe",
        LocalAppData "\JellyfinDesktop\jellyfin-desktop.exe",
        LocalAppData "\Programs\Jellyfin\Jellyfin Desktop\jellyfin-desktop.exe",
        
        ; Legacy Paths (Jellyfin Media Player)
        A_ProgramFiles "\Jellyfin\Jellyfin Media Player\JellyfinMediaPlayer.exe",
        A_ProgramFiles " (x86)\Jellyfin\Jellyfin Media Player\JellyfinMediaPlayer.exe",
        LocalAppData "\JellyfinMediaPlayer\JellyfinMediaPlayer.exe",
        LocalAppData "\Programs\Jellyfin\Jellyfin Media Player\JellyfinMediaPlayer.exe"
    ]
    
    ; Loop through the folders and check if the .exe exists
    for path in PathsToCheck {
        if FileExist(path) {
            return path
        }
    }
    
    ; Fallback: Check the Windows Registry for both executables
    Executables := ["jellyfin-desktop.exe", "JellyfinMediaPlayer.exe"]
    for exe in Executables {
        try {
            regPath := RegRead("HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\" exe)
            if FileExist(regPath) {
                return regPath
            }
        }
    }
    
    return "" ; Returns blank if completely undetected
}