import Quickshell
import Quickshell.Services.Greetd
import QtQml
import "../LockScreen"

Scope {
    id: root
    property string pendingPassword: ""
    property bool cancelling: false

    FloatingWindow {
        color: "#0d1117"
        Lock {
            id: login
            anchors.fill: parent
            onSubmitRequested: (password) => {
                if (!Greetd.available) {
                    login.unavailable()
                    return
                }
                root.pendingPassword = password
                Greetd.createSession("maki")
            }
        }
    }

    Connections {
        target: Greetd

        function onAuthMessage(message, error, responseRequired, echoResponse) {
            if (!responseRequired) {
                if (error) console.warn("greetd:", message)
                return
            }
            // This single-user greeter supports password auth. Never send the
            // password to a second or visible (e.g. OTP) PAM prompt.
            if (root.pendingPassword === "" || echoResponse) {
                root.cancelling = true
                Greetd.cancelSession()
                login.error()
                return
            }
            Greetd.respond(root.pendingPassword)
            root.pendingPassword = ""
        }

        function onReadyToLaunch() {
            root.pendingPassword = ""
            login.succeeded()
            // greetd owns the PAM session; UWSM manages the user's Hyprland.
            Greetd.launch(["/run/current-system/sw/bin/uwsm", "start", "-e", "-D", "Hyprland", "hyprland.desktop"])
        }

        function onAuthFailure(message) {
            root.pendingPassword = ""
            if (root.cancelling) {
                root.cancelling = false
                return
            }
            login.failed()
        }

        function onError(message) {
            console.error("greetd:", message)
            root.pendingPassword = ""
            login.unavailable()
        }
    }
}
