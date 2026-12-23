import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pam
import QtQuick
import "../components"

Scope {
    id: root

    LockScreenStateMachine {
        id: fsm
        onSubmitRequested: {
            if (!pam.start()) root.dispatch(LockScreenEvent.Type.AuthUnavailable)
        }
        onAuthenticated: sessionLock.locked = false
    }

    LockScreenEvent {
        id: event
        type: LockScreenEvent.Type.Open
    }

    function dispatch(type: int): void {
        event.type = type
        fsm.dispatch(event)
    }

    function input(text: string): void {
        event.type = LockScreenEvent.Type.Input
        event.text = text
        fsm.dispatch(event)
    }

    IpcHandler {
        target: "lock"
        function lock(): void { root.activate() }
    }

    function activate(): void {
        root.dispatch(LockScreenEvent.Type.Open)
        sessionLock.locked = true
    }

    Timer {
        id: retryTimer
        interval: fsm.retryDelayMs
        onTriggered: root.dispatch(LockScreenEvent.Type.RetryReady)
    }

    PamContext {
        id: pam
        config: "qslock"

        onPamMessage: {
            if (pam.responseRequired && fsm.pendingPassword.length > 0) {
                pam.respond(fsm.pendingPassword)
                fsm.pendingPassword = ""
            }
        }

        onCompleted: (result) => {
            if (result === PamResult.Success) {
                root.dispatch(LockScreenEvent.Type.AuthSuccess)
            } else if (result === PamResult.Failed) {
                root.dispatch(LockScreenEvent.Type.AuthFailed)
                retryTimer.start()
            } else {
                root.dispatch(LockScreenEvent.Type.AuthError)
                retryTimer.start()
            }
        }

        onError: (error) => console.error("PAM error:", PamError.toString(error))
    }

    WlSessionLock {
        id: sessionLock

        onLockedChanged: {
            if (!locked) root.dispatch(LockScreenEvent.Type.Open)
        }

        WlSessionLockSurface {
            LockScreen {
                anchors.fill: parent
                model: fsm
                onInputRequested: (text) => root.input(text)
                onBackspaceRequested: root.dispatch(LockScreenEvent.Type.Backspace)
                onSubmitRequested: root.dispatch(LockScreenEvent.Type.Submit)
            }
        }
    }
}
