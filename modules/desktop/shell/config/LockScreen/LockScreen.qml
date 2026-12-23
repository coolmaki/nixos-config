import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pam
import QtQuick

Scope {
    id: root
    property var surfaces: []
    property string pendingPassword: ""

    function eachSurface(action): void {
        for (const surface of surfaces) action(surface)
    }

    IpcHandler {
        target: "lock"
        function lock(): void { root.activate() }
    }

    function activate(): void {
        eachSurface((surface) => surface.open())
        sessionLock.locked = true
    }

    PamContext {
        id: pam
        config: "qslock"

        onPamMessage: {
            if (pam.responseRequired && root.pendingPassword.length > 0) {
                pam.respond(root.pendingPassword)
                root.pendingPassword = ""
            }
        }

        onCompleted: (result) => {
            root.pendingPassword = ""
            if (result === PamResult.Success) {
                root.eachSurface((surface) => surface.succeeded())
                // Do not fade the secure lock surface transparent: Wayland
                // deliberately hides the session behind a locked surface.
                releaseTimer.start()
            } else if (result === PamResult.Failed) {
                root.eachSurface((surface) => surface.failed())
            } else {
                root.eachSurface((surface) => surface.error())
            }
        }

        onError: (error) => console.error("PAM error:", PamError.toString(error))
    }

    Timer {
        id: releaseTimer
        interval: 200
        onTriggered: sessionLock.locked = false
    }

    WlSessionLock {
        id: sessionLock

        onLockedChanged: {
            if (!locked) {
                root.pendingPassword = ""
                root.eachSurface((surface) => surface.open())
            }
        }

        WlSessionLockSurface {
            Lock {
                id: surface
                anchors.fill: parent
                loadingText: "Unlocking…"
                Component.onCompleted: root.surfaces = root.surfaces.concat([surface])
                Component.onDestruction: root.surfaces = root.surfaces.filter((item) => item !== surface)

                onSubmitRequested: (password) => {
                    root.pendingPassword = password
                    if (!pam.start()) {
                        root.pendingPassword = ""
                        root.eachSurface((item) => item.unavailable())
                    }
                }
            }
        }
    }
}
