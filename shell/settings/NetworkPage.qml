import QtQuick
import Quickshell
import qs
import qs.services

Page {
    id: root

    property string joining       // the network whose password is being typed

    name: "network"
    Component.onCompleted: Net.scanning = true
    Component.onDestruction: Net.scanning = false

    Entry {
        words: "wifi internet"
        Flip {
            cols: 104
            noteCol: 40
            name: "wifi"
            on: Net.wifiOn
            busy: on && !Net.wifiName && Net.networks.some(n => n.busy)
            note: !on ? "off" : busy ? "one moment" : Net.wifiName ? "connected to " + Net.wifiName : "not connected"
            onFlipped: v => Net.setWifi(v)
        }
    }
    Head { text: "networks nearby"; here: Net.wifiOn }
    Line { shown: Net.wifiOn && Net.problem; name: "could not connect"; note: Net.problem; noteInk: Theme.warn }
    Entry {
        shown: Net.wifiOn && !Net.networks.length && !Find.on
        Campfire {}
        T { x: Theme.x(7); y: Theme.y(2); text: "Looking for networks."; color: Theme.dim }
    }
    Repeater {
        // by name, so that a new scan leaves the row the user is typing in where it is
        model: ScriptModel { values: Net.wifiOn ? Net.networks.map(n => n.name) : [] }
        Line {
            id: line
            required property string modelData
            readonly property var net: Net.networks.find(n => n.name === modelData) ?? ({ level: 0 })
            readonly property bool typing: root.joining === modelData

            function join() {
                if (!password.text) return;
                Net.join(modelData, password.text);
                stop();
            }
            function stop() {
                root.joining = "";
                password.text = "";
                toggle.forceActiveFocus();
            }

            name: modelData
            pic: "wifi"
            level: net.level
            plain: !typing
            busy: net.busy ?? false
            note: net.busy ? "one moment" : net.connected ? "connected" : net.known ? "known" : net.secured ? "needs a password" : "open to everyone"
            buttons: [
                Button {
                    visible: line.net.known ?? false
                    text: "forget"
                    ink: Theme.dim
                    onPressed: line.ask("Forget this network and its password?", () => Net.forget(line.modelData))
                },
                Button {
                    id: toggle
                    visible: !line.typing && !line.net.busy
                    text: line.net.connected ? "disconnect" : "connect"
                    ink: Theme.accent
                    onPressed: {
                        if (line.net.connected) Net.leave(line.modelData);
                        else if (line.net.known || !line.net.secured) Net.join(line.modelData);
                        else {
                            root.joining = line.modelData;
                            password.take();
                        }
                    }
                }
            ]
            Row {
                x: Theme.x(line.noteCol)
                visible: line.typing
                spacing: Theme.x(2)
                Keys.onEscapePressed: line.stop()
                Field { id: password; cols: 36; secret: true; hint: "password"; onAccepted: line.join() }
                Button { text: "connect"; ink: Theme.accent; onPressed: line.join() }
                Button { text: "cancel"; onPressed: line.stop() }
            }
        }
    }
    Head { text: "more" }
    Entry {
        words: "tailnet tailscale reach your other computers"
        shown: Machine.has("tailscale")
        Flip { cols: 104; noteCol: 40; name: "tailnet"; note: "reach your other computers"; on: Net.tailnet; onFlipped: v => Net.setTailnet(v) }
    }
}
