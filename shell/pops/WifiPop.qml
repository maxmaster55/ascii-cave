import QtQuick
import Quickshell
import qs
import qs.services

Pop {
    id: root

    property string chosen // the network whose password or [ disconnect ] is on screen

    title: "wifi"
    page: "network"
    Component.onCompleted: { Net.problem = ""; Net.scanning = true; }
    Component.onDestruction: Net.scanning = false

    Flip {
        cols: root.cols
        name: "wifi"
        pic: "wifi"
        on: Net.wifiOn
        note: !on ? "off" : Net.wifiName || "not connected"
        onFlipped: v => Net.setWifi(v)
    }
    Gap {}
    Say { visible: !Net.wifiOn; text: "Switch it on to see the networks nearby." }
    Say { visible: Net.wifiOn && Net.problem; text: "Could not connect: " + Net.problem; color: Theme.warn }
    Row {
        visible: Net.wifiOn && !Net.networks.length
        spacing: Theme.x(2)
        Campfire { small: true }
        Say { text: "looking for networks" }
    }
    Scroll {
        id: list
        visible: Net.wifiOn && Net.networks.length
        width: Theme.x(root.cols)
        height: Theme.y(Math.min(10, allRows))
        Repeater {
            // by name, so that a new scan leaves the row the user is typing in where it is
            model: ScriptModel { values: Net.networks.map(n => n.name) }
            Column {
                id: line
                required property string modelData
                readonly property var net: Net.networks.find(n => n.name === modelData) ?? ({ level: 0 })
                readonly property bool open: root.chosen === modelData

                function join() {
                    if (!password.text) return;
                    Net.join(modelData, password.text);
                    stop();
                }
                function stop() {
                    root.chosen = password.text = "";
                    row.forceActiveFocus();
                }

                Choice {
                    id: row
                    pic: "wifi"
                    level: line.net.level
                    name: line.modelData
                    on: line.net.connected ?? false
                    busy: line.net.busy ?? false
                    note: busy ? "" : on ? "connected" : line.net.known ? "known" : line.net.secured ? "locked" : "open"
                    onPressed: {
                        if (busy) return;
                        if (line.open) line.stop();
                        else if (on || !line.net.known && line.net.secured) {
                            root.chosen = line.modelData;
                            if (!on) password.take();
                        } else Net.join(line.modelData);
                    }
                }
                Row {
                    visible: line.open
                    leftPadding: Theme.x(4)
                    spacing: Theme.x(1)
                    Keys.onEscapePressed: line.stop()
                    Button { visible: row.on; text: "disconnect"; ink: Theme.accent; onPressed: { Net.leave(line.modelData); line.stop(); } }
                    Field { id: password; visible: !row.on; cols: 23; secret: true; hint: "password"; onAccepted: line.join() }
                    Button { visible: !row.on; text: "connect"; ink: Theme.accent; onPressed: line.join() }
                }
            }
        }
    }
}
