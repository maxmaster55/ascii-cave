import QtQuick
import Quickshell
import qs
import qs.services

Page {
    name: "bluetooth"
    Component.onDestruction: if (Blue.looking) Blue.look(false)

    Entry {
        words: "bluetooth"
        Flip { cols: 104; noteCol: 40; name: "bluetooth"; note: on ? "" : "switch it on to see your devices"; on: Blue.on; onFlipped: v => Blue.set(v) }
    }
    Head { text: "devices"; here: Blue.on }
    Repeater {
        model: ScriptModel { values: Blue.on ? Blue.devices.map(d => d.id) : [] }
        Line {
            id: line
            required property string modelData
            readonly property var device: Blue.devices.find(d => d.id === modelData) ?? ({})

            name: device.name || modelData
            busy: device.busy ?? false
            note: device.busy ? "one moment" : device.connected ? "connected" : device.paired ? "known" : "new"
            buttons: [
                Button {
                    visible: line.device.paired ?? false
                    text: "forget"
                    ink: Theme.dim
                    onPressed: line.ask("Forget this device?", () => Blue.forget(line.modelData))
                },
                Button {
                    visible: !line.device.busy
                    text: line.device.connected ? "disconnect" : line.device.paired ? "connect" : "pair"
                    ink: Theme.accent
                    onPressed: line.device.connected ? Blue.leave(line.modelData) : Blue.join(line.modelData)
                }
            ]
        }
    }
    Line {
        shown: Blue.on
        name: "new device"
        busy: Blue.looking
        note: Blue.looking ? "looking, hold the button on the device" : ""
        buttons: Button { text: Blue.looking ? "stop" : "look for one"; ink: Theme.accent; onPressed: Blue.look(!Blue.looking) }
    }
}
