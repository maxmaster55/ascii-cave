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
    property string page: "power" // the page the settings show
    property bool locked: false   // set by Lock.qml only

    // The launcher and the control centre lie over everything, so at most one of them is open.
    function toggle(name) {
        const open = !root[name] && !locked;
        launcher = control = false;
        root[name] = open;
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
