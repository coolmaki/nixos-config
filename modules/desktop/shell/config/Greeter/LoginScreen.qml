import Quickshell
import Quickshell.Services.Greetd
import QtQml
import QtQuick
import "../components"
import ".."

Scope {
    id: root
    property string username: Quickshell.env("QS_GREETER_USER") || ""
    property string uwsm: Quickshell.env("QS_GREETER_UWSM") || ""
    property bool cancelling: false

    LockScreenStateMachine {
        id: fsm
        onSubmitRequested: {
            if (!Greetd.available || root.username === "" || root.uwsm === "") {
                root.dispatch(LockScreenEvent.Type.AuthUnavailable)
                return
            }
            Greetd.createSession(root.username)
        }
        onAuthenticated: Greetd.launch([root.uwsm, "start", "-e", "-D", "Hyprland", "hyprland.desktop"])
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

    Timer {
        id: retryTimer
        interval: fsm.retryDelayMs
        onTriggered: root.dispatch(LockScreenEvent.Type.RetryReady)
    }

    FloatingWindow {
        color: Theme.bg

        LockScreen {
            anchors.fill: parent
            model: fsm
            onInputRequested: (text) => root.input(text)
            onBackspaceRequested: root.dispatch(LockScreenEvent.Type.Backspace)
            onSubmitRequested: root.dispatch(LockScreenEvent.Type.Submit)
        }
    }

    Connections {
        target: Greetd

        function onAuthMessage(message, error, responseRequired, echoResponse) {
            // Quickshell acknowledges informational PAM messages itself.
            if (!responseRequired) {
                if (error) console.warn("greetd:", message)
                return
            }

            // This greeter supports one hidden password prompt. Never send a
            // password to a second or visible (e.g. OTP) authentication prompt.
            if (fsm.pendingPassword === "" || echoResponse) {
                root.cancelling = true
                Greetd.cancelSession()
                root.dispatch(LockScreenEvent.Type.AuthError)
                retryTimer.start()
                return
            }
            Greetd.respond(fsm.pendingPassword)
            fsm.pendingPassword = ""
        }

        function onReadyToLaunch() {
            fsm.pendingPassword = ""
            root.dispatch(LockScreenEvent.Type.AuthSuccess)
        }

        function onAuthFailure(message) {
            fsm.pendingPassword = ""
            if (root.cancelling) {
                root.cancelling = false
                return
            }
            console.warn("greetd authentication failed:", message)
            root.dispatch(LockScreenEvent.Type.AuthFailed)
            retryTimer.start()
        }

        function onError(message) {
            console.error("greetd:", message)
            root.cancelling = false
            root.dispatch(LockScreenEvent.Type.AuthUnavailable)
        }
    }
}
