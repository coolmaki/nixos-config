import Quickshell
import Quickshell.Io
import QtQuick
import ".."

Text {
    id: vpnIndicator
    color: Theme.accent.content
    font.pixelSize: 16
    text: "\uf023"
    visible: vpnConnected

    property bool vpnConnected: false

    FileView {
        id: vpnStatus
        path: "/run/vpn-status"
        watchChanges: true
        preload: true
        onFileChanged: this.reload()
        onLoaded: vpnConnected = vpnStatus.text().trim() === "active"
    }
}
