pragma Singleton
import Quickshell
import QtQuick

Singleton {
    // ------------------------------------------------------------
    // Meta
    // ------------------------------------------------------------

    readonly property bool dark: true

    // ------------------------------------------------------------
    // Surface hierarchy
    // ------------------------------------------------------------

    readonly property color bg:       "#0d1117"
    readonly property color neutral:  "#161b22"
    readonly property color overlay:  "#21262d"
    readonly property color selected: "#30363d"
    readonly property color border:   "#30363d"

    // ------------------------------------------------------------
    // Text hierarchy
    // ------------------------------------------------------------

    readonly property color primary:   "#c9d1d9"
    readonly property color secondary: "#8b949e"
    readonly property color disabled:  "#484f58"

    // ------------------------------------------------------------
    // Semantic — paired content / surface
    // ------------------------------------------------------------

    readonly property QtObject accent: QtObject {
        // readonly property color content: "#58a6ff"
        readonly property color content: "#be8fff"
        readonly property color surface: "#0d2847"
    }

    readonly property QtObject success: QtObject {
        readonly property color content: "#3fb950"
        readonly property color surface: "#0d3320"
    }

    readonly property QtObject warn: QtObject {
        readonly property color content: "#d29922"
        readonly property color surface: "#341a00"
    }

    readonly property QtObject error: QtObject {
        readonly property color content: "#ff7b72"
        readonly property color surface: "#490202"
    }
}
