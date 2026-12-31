// Which panels are open. The bar, the panels themselves and the keys (`quickshell ipc`) all go through here.
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property bool launcher: false
    property bool control: false
    property bool settings: false
    property string pop: ""       // the icon of the bar with its small panel open, empty: none; see Drop.qml
    property var popScreen: null  // and where that icon is
    property real popX: 0
    property string page: "power" // the page the settings show
    property bool locked: false   // set by Lock.qml only

    // Panels that lie over everything: at most one of them is open.
    function toggle(name) {
        const open = !root[name] && !locked;
        launcher = control = false;
        pop = "";
        root[name] = open;
    }
    function drop(name, screen, x) {
        const open = !locked && (pop !== name || popScreen !== screen);
        launcher = control = false;
        popScreen = screen;
        popX = x;
        pop = open ? name : "";
    }
    function showSettings(name) {
        page = name;
        settings = false;
        toggle("settings");
    }

    IpcHandler { target: "launcher"; function toggle(): void { root.toggle("launcher"); } }
    IpcHandler { target: "control"; function toggle(): void { root.toggle("control"); } }
    IpcHandler { target: "settings"; function toggle(): void { root.toggle("settings"); } }
}
