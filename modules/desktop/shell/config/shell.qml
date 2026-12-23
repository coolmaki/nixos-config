import Quickshell
import "Bar"
import "Launcher"
import "PowerMenu"
import "LockScreen"
import "DesktopSplash"

Scope {
    DesktopSplash { id: splash }
    Bar { onReady: splash.barReady = true }
    Launcher {}
    PowerMenu {}
    LockScreen {}
}
