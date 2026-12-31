// The small panel under an icon of the bar. It hangs from the bar with a mark below its icon, and rolls down.
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.pops
import qs.services

Sheet {
    id: root

    readonly property var parts: ({ messages: messages, tailnet: tailnet, wifi: wifi, bluetooth: bluetooth, screen: screenPop, sound: sound, battery: battery })
    readonly property int col: Math.round(Panels.popX / Theme.cellW)  // of the icon's middle
    property real open: 1                                             // how far it has rolled down

    name: "pop"
    panel: view
    screen: Panels.popScreen
    exclusionMode: ExclusionMode.Normal // the bar stays free: a click on the next icon goes there at once

    Component { id: messages; MessagesPop {} }
    Component { id: tailnet; TailnetPop {} }
    Component { id: wifi; WifiPop {} }
    Component { id: bluetooth; BluetoothPop {} }
    Component { id: screenPop; ScreenPop {} }
    Component { id: sound; SoundPop {} }
    Component { id: battery; BatteryPop {} }

    NumberAnimation on open { id: roll; from: 0; to: 1; duration: Power.lively ? 160 : 0 }
    Connections { target: Panels; function onPopChanged() { if (Panels.pop) roll.restart(); } }

    Item {
        id: view
        x: Theme.x(Math.max(1, Math.min(Math.floor(root.width / Theme.cellW) - frame.cols - 1, root.col - Math.floor(frame.cols / 2))))
        width: frame.width
        height: Theme.y(Math.ceil(frame.rows * root.open))
        clip: true

        Frame {
            id: frame
            cols: (part.item?.cols ?? 40) + 6
            rows: Math.round((part.item?.height ?? 0) / Theme.cellH) + 4
            ink: Theme.accent
            title: "[ " + (part.item?.title ?? "") + " ]"
        }
        T { // the mark
            x: Theme.x(Math.max(1, Math.min(frame.cols - 2, root.col - Math.round(view.x / Theme.cellW))))
            text: "^"
            color: Theme.bright
        }
        Loader { id: part; x: Theme.x(3); y: Theme.y(2); sourceComponent: root.parts[Panels.pop] ?? null }
        Button {
            x: Theme.x(frame.cols - 3) - width
            y: Theme.y(frame.rows - 1)
            color: hot ? Theme.text : Theme.ground
            text: "more"
            ink: Theme.dim
            onPressed: Panels.showSettings(part.item.page)
        }
    }
}
