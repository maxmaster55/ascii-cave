// After a login the screen is dark, a spark falls, and the light of the fire uncovers the desktop. `cave start` writes
// "dark" into the file, and the first shell that reads it lights the fire: a restarted one finds it burning.
import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: root

    property bool burning: false
    readonly property bool busy: Panels.locked || Panels.launcher || Panels.control || Panels.settings
    onBusyChanged: if (busy) burning = false

    FileView {
        id: flag
        path: Quickshell.env("XDG_RUNTIME_DIR") + "/cave-fire"
        blockLoading: true
        blockWrites: true
        printErrors: false
    }
    Component.onCompleted: {
        if (flag.text().trim() !== "dark") return;
        flag.setText("lit");
        burning = Prefs.moving && !busy;
    }
    Variants {
        model: root.burning ? [...Quickshell.screens] : []
        Veil { name: "kindle"; seconds: 2.5; onOver: root.burning = false }
    }
}
