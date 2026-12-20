import Quickshell
import Quickshell.Io
import Quickshell.Networking
import QtQuick
import ".."

Text {
    color: isVpnConnected ? Theme.accent.content : Theme.secondary
    font.pixelSize: 18
    text: isVpnConnected ? "\udb85\udebf" : "\udb81\udda9"
    visible: isNetworkConnected

    readonly property bool isNetworkConnected: Networking.connectivity == NetworkConnectivity.Full    
    property bool isVpnConnected: false

    FileView {
        id: vpnStatus
        path: "/run/vpn-status"
        watchChanges: true
        preload: true
        onFileChanged: this.reload()
        onLoaded: isVpnConnected = vpnStatus.text().trim() === "active"
    }
}
