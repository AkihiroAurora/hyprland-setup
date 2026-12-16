//@ pragma UseQApplication
//@ pragma DefaultEnv QT_QPA_PLATFORMTHEME=gtk3
//@ pragma IconTheme Dracula

import Quickshell
import "bar"
import "app-launcher"
import "notifications"
import "osd"
import "wallpaper"

ShellRoot {
    Bar {}
    AppLauncher {}
    NotificationPopup {}
    OSD {}
    WallpaperManager {}
}
