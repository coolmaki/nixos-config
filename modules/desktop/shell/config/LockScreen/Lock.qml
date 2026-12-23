import Quickshell
import QtQuick
import ".."

// The same password UI is used by the greetd greeter and the session locker.
// Neither the authentication service nor the Wayland window type lives here.
Rectangle {
    id: root
    color: Theme.bg
    focus: true

    property string loadingText: "Starting desktop…"
    property bool startupLoading: false
    signal submitRequested(string password)
    signal dismissRequested()

    LockScreenStateMachine {
        id: fsm
        onSubmitRequested: {
            root.submitRequested(pendingPassword)
            pendingPassword = ""
        }
    }

    LockScreenEvent { id: event; type: LockScreenEvent.Type.Open }

    function dispatch(type: int): void {
        event.type = type
        fsm.dispatch(event)
    }

    function open(): void { dispatch(LockScreenEvent.Type.Open) }
    function succeeded(): void { dispatch(LockScreenEvent.Type.AuthSuccess) }
    function failed(): void {
        dispatch(LockScreenEvent.Type.AuthFailed)
        retryTimer.start()
    }
    function error(): void {
        dispatch(LockScreenEvent.Type.AuthError)
        retryTimer.start()
    }
    function unavailable(): void { dispatch(LockScreenEvent.Type.AuthUnavailable) }

    Component.onCompleted: {
        if (startupLoading) succeeded()
    }

    property int dotCount: 0

    Timer {
        id: retryTimer
        interval: fsm.retryDelayMs
        onTriggered: root.dispatch(LockScreenEvent.Type.RetryReady)
    }

    Timer {
        interval: 400
        running: fsm.state === fsm.checking
        repeat: true
        onTriggered: root.dotCount = (root.dotCount + 1) % 4
    }

    SystemClock { id: clock; precision: SystemClock.Minutes }

    Text {
        id: clockText
        anchors {
            horizontalCenter: parent.horizontalCenter
            top: parent.top
            topMargin: 80
        }
        color: Theme.primary
        font.pixelSize: 48
        text: Qt.formatDateTime(clock.date, "HH:mm")
    }

    Text {
        anchors {
            horizontalCenter: parent.horizontalCenter
            top: clockText.bottom
            topMargin: 4
        }
        color: Theme.secondary
        font.pixelSize: 18
        text: Qt.formatDateTime(clock.date, "dddd, d MMMM")
    }

    Text {
        id: passwordDisplay
        anchors {
            horizontalCenter: parent.horizontalCenter
            top: parent.verticalCenter
            topMargin: -30
        }
        color: fsm.state === fsm.backoff || fsm.state === fsm.unavailable
            ? Theme.error.content : Theme.primary
        font.pixelSize: 24
        text: "●".repeat(Array.from(fsm.password).length)
    }

    Rectangle {
        id: inputLine
        anchors {
            horizontalCenter: parent.horizontalCenter
            top: passwordDisplay.bottom
            topMargin: 8
        }
        width: 280
        height: 2
        color: {
            if (fsm.state === fsm.backoff || fsm.state === fsm.unavailable)
                return Theme.error.content
            if (fsm.state === fsm.checking || fsm.state === fsm.loading)
                return Theme.warn.content
            return Theme.secondary
        }
    }

    Text {
        anchors {
            horizontalCenter: parent.horizontalCenter
            top: inputLine.bottom
            topMargin: 10
        }
        color: fsm.state === fsm.backoff || fsm.state === fsm.unavailable
            ? Theme.error.content : Theme.secondary
        font.pixelSize: 13
        text: {
            if (fsm.state === fsm.loading) return root.loadingText
            if (fsm.state === fsm.unavailable) return "Authentication unavailable"
            if (fsm.state === fsm.backoff) {
                if (fsm.authError) return "Authentication error"
                var msg = "Wrong password (" + fsm.attempts + " attempt"
                    + (fsm.attempts > 1 ? "s" : "") + ")"
                if (fsm.attempts >= 5)
                    msg += " — wait " + (fsm.retryDelayMs / 1000) + "s"
                return msg
            }
            if (fsm.state === fsm.checking)
                return "Checking" + ".".repeat(root.dotCount)
            return ""
        }
    }

    Keys.onPressed: (keyEvent) => {
        if (keyEvent.key === Qt.Key_Escape) {
            root.dismissRequested()
            return
        }
        if (keyEvent.modifiers & (Qt.ControlModifier | Qt.MetaModifier))
            return
        if (keyEvent.key === Qt.Key_Return || keyEvent.key === Qt.Key_Enter) {
            root.dispatch(LockScreenEvent.Type.Submit)
            return
        }
        if (keyEvent.key === Qt.Key_Backspace) {
            root.dispatch(LockScreenEvent.Type.Backspace)
            return
        }
        if (/[\u0000-\u001f\u007f]/.test(keyEvent.text))
            return
        if (keyEvent.text.length > 0) {
            event.type = LockScreenEvent.Type.Input
            event.text = keyEvent.text
            fsm.dispatch(event)
        }
    }
}
