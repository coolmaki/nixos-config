import Quickshell
import Quickshell.Bluetooth
import QtQuick
import ".."

Text {
    font.pixelSize: 20
    text: "\udb80\udcaf"   
    color: devicesConnected ? Theme.accent.content : Theme.secondary
    visible: adapterEnabled

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool adapterEnabled: adapter?.enabled ?? false
    readonly property bool devicesConnected: {
        var devices = adapter?.devices?.values;
        
        if (!devices){
            return false
        }

        for (var i = 0; i < devices.length; i++) {
            var device = devices[i]
            if (device.connected) return true
        }

        return false
    }
}