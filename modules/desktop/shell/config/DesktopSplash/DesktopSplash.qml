import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import "../LockScreen"

Scope {
    id: root
    property bool barReady: false
    property bool wallpaperReady: false
    property bool failed: false
    property bool shown: true
    property real coverOpacity: 1

    function reveal(): void {
        if (shown && !fade.running) fade.start()
    }

    onBarReadyChanged: {
        if (barReady && wallpaperReady) reveal()
    }
    onWallpaperReadyChanged: {
        if (barReady && wallpaperReady) reveal()
    }

    Process {
        id: wallpaper
        command: ["start-desktop-wallpaper"]
        running: true
        onExited: (code, status) => {
            if (code === 0) root.wallpaperReady = true
            else root.failed = true
        }
    }

    // Do not leave a broken startup silently covering the session forever.
    // The user can explicitly dismiss the cover, or fix startup from a TTY.
    Timer {
        interval: 15000
        running: root.shown
        onTriggered: {
            if (!root.barReady || !root.wallpaperReady) root.failed = true
        }
    }

    NumberAnimation {
        id: fade
        target: root
        property: "coverOpacity"
        from: 1
        to: 0
        duration: 450
        easing.type: Easing.InOutQuad
        onStopped: root.shown = false
    }

    Variants {
        model: Quickshell.screens
        delegate: Component {
            PanelWindow {
                required property var modelData
                screen: modelData
                anchors { top: true; bottom: true; left: true; right: true }
                visible: root.shown
                color: "transparent"
                WlrLayershell.layer: WlrLayer.Overlay
                WlrLayershell.keyboardFocus: root.failed ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

                Lock {
                    anchors.fill: parent
                    opacity: root.coverOpacity
                    startupLoading: true
                    loadingText: root.failed
                        ? "Startup incomplete — press Escape to show desktop"
                        : "Starting desktop…"
                    onDismissRequested: {
                        if (root.failed) root.reveal()
                    }
                }
            }
        }
    }
}
