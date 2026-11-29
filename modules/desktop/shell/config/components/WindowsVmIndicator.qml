import Quickshell
import Quickshell.Io
import QtQuick
import ".."

Text {
    id: vmIndicator
    color: Theme.secondary
    font.pixelSize: 16
    text: "\ue62a"
    visible: vmRunning

    property bool vmRunning: false

    Process {
        id: vmPoll
        command: ["podman", "container", "inspect", "windows11", "--format", "{{.State.Running}}"]
        stdout: StdioCollector {
            onStreamFinished: vmRunning = this.text.trim() === "true"
        }
        onRunningChanged: { if (!running) pollTimer.start() }
    }

    Timer {
        id: pollTimer
        interval: 5000
        onTriggered: vmPoll.running = true
    }

    Component.onCompleted: vmPoll.running = true
}