import Quickshell
import QtQuick
import ".."

// Password UI only. The owner supplies the state machine and handles input,
// authentication, and the window/surface used to display it.
Rectangle {
    id: root
    required property var model
    signal inputRequested(string text)
    signal backspaceRequested()
    signal submitRequested()

    color: Theme.bg
    focus: true

    property int dotCount: 0

    Timer {
        interval: 400
        running: root.model.state === root.model.checking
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
        color: root.model.state === root.model.backoff || root.model.state === root.model.unavailable
            ? Theme.error.content : Theme.primary
        font.pixelSize: 24
        text: "●".repeat(Array.from(root.model.password).length)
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
            if (root.model.state === root.model.backoff) return Theme.error.content
            if (root.model.state === root.model.unavailable) return Theme.error.content
            if (root.model.state === root.model.checking) return Theme.warn.content
            return Theme.secondary
        }
    }

    Text {
        anchors {
            horizontalCenter: parent.horizontalCenter
            top: inputLine.bottom
            topMargin: 10
        }
        color: root.model.state === root.model.backoff || root.model.state === root.model.unavailable
            ? Theme.error.content : Theme.secondary
        font.pixelSize: 13
        text: {
            if (root.model.state === root.model.unavailable)
                return "Authentication unavailable"
            if (root.model.state === root.model.backoff) {
                if (root.model.authError) return "Authentication error"
                var msg = "Wrong password (" + root.model.attempts + " attempt"
                    + (root.model.attempts > 1 ? "s" : "") + ")"
                if (root.model.attempts >= 5)
                    msg += " — wait " + (root.model.retryDelayMs / 1000) + "s"
                return msg
            }
            if (root.model.state === root.model.checking)
                return "Checking" + ".".repeat(root.dotCount)
            return ""
        }
    }

    Keys.onPressed: (event) => {
        if (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier))
            return

        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            root.submitRequested()
            return
        }

        if (event.key === Qt.Key_Backspace) {
            root.backspaceRequested()
            return
        }

        if (/[\u0000-\u001f\u007f]/.test(event.text))
            return

        if (event.text.length > 0)
            root.inputRequested(event.text)
    }
}
