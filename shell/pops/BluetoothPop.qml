import QtQuick
import Quickshell
import qs
import qs.services

Pop {
    id: root

    property string chosen // the device whose [ disconnect ] is on screen

    title: "bluetooth"
    page: "bluetooth"
    Component.onDestruction: if (Blue.looking) Blue.look(false)

    Flip {
        cols: root.cols
        name: "bluetooth"
        pic: "bluetooth"
        on: Blue.on
        note: on ? "on" : "off"
        onFlipped: v => Blue.set(v)
    }
    Gap {}
    Say { visible: !Blue.on; text: "Switch it on to see your devices." }
    Say { visible: Blue.on && !Blue.devices.length; text: "No devices yet." }
    Scroll {
        visible: Blue.on && Blue.devices.length
        width: Theme.x(root.cols)
        height: Theme.y(Math.min(10, allRows))
        Repeater {
            model: ScriptModel { values: Blue.devices.map(d => d.id) }
            Column {
                id: line
                required property string modelData
                readonly property var device: Blue.devices.find(d => d.id === modelData) ?? ({})
                Choice {
                    id: row
                    pic: "bluetooth"
                    name: line.device.name || line.modelData
                    on: line.device.connected ?? false
                    busy: line.device.busy ?? false
                    note: busy ? "" : on ? "connected" : line.device.paired ? "known" : "new"
                    onPressed: {
                        if (busy) return;
                        if (on) root.chosen = root.chosen === line.modelData ? "" : line.modelData;
                        else Blue.join(line.modelData);
                    }
                }
                Button {
                    x: Theme.x(4)
                    visible: row.on && root.chosen === line.modelData
                    text: "disconnect"
                    ink: Theme.accent
                    onPressed: { root.chosen = ""; Blue.leave(line.modelData); }
                }
            }
        }
    }
    Gap { visible: Blue.on }
    Row {
        visible: Blue.on
        spacing: Theme.x(2)
        Button { text: Blue.looking ? "stop" : "look for a new device"; ink: Theme.accent; onPressed: Blue.look(!Blue.looking) }
        Campfire { visible: Blue.looking; small: true }
        T { visible: Blue.looking; text: "looking"; color: Theme.dim }
    }
}
