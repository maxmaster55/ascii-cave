// The charger comes or goes. A battery in 3D takes the plug, with lightning, and fills up with fire: the picture is
// world/charge.frag, the number below it is ours. Where nothing may move, a small panel says the same.
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.cave
import qs.services

Scope {
    id: root

    property bool shown: false
    property bool plugged: false
    property bool playing: false
    readonly property string says: !plugged ? "unplugged" : Power.status === "full" ? "full" : Power.status === "resting" ? "plugged in" : "charging"

    function show(on) {
        if (Panels.locked || !Power.percent) return;
        plugged = on;
        shown = playing = false; // starts over when it is still there
        if (Power.lively && Scene.world) { playing = true; return; }
        shown = true;
        stay.interval = on ? 3200 : 2000;
        stay.restart();
    }

    Timer { id: starting; running: true; interval: 3000 } // UPower has to find the charger first
    Timer { id: stay; onTriggered: root.shown = false }
    Connections {
        target: Power
        function onUnpluggedChanged() { if (!starting.running) root.show(!Power.unplugged); }
    }
    Connections { target: Panels; function onLockedChanged() { root.shown = root.playing = false; } }

    Variants {
        model: root.playing ? [Theme.laptop] : []

        Veil {
            id: scene

            // The fire rises after the blow, a little past the charge and back
            readonly property real rise: root.plugged ? Math.max(0, Math.min(1, (share * seconds - .55) / 1.5)) : 1
            readonly property real filled: Power.percent / 100 * (1 - Math.pow(1 - rise, 3))

            name: "charge"
            seconds: root.plugged ? 4.2 : 2.4
            more: Qt.vector4d(Power.percent / 100, filled, root.plugged ? 1 : 0, seconds)
            onOver: root.playing = false

            Column {
                visible: scene.share * scene.seconds > .3 && scene.share * scene.seconds < scene.seconds - .3
                anchors.horizontalCenter: parent.horizontalCenter
                y: Theme.y(Math.round(parent.height / Theme.cellH * .44) + 9)
                spacing: Theme.cellH

                T {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Cells.big(String(Math.round(scene.filled * 100)))
                    color: root.plugged ? Theme.bright : Theme.text
                }
                T { anchors.horizontalCenter: parent.horizontalCenter; text: root.says; color: root.plugged ? Theme.accent : Theme.dim }
            }
        }
    }

    LazyLoader {
        active: root.shown

        PanelWindow {
            id: panel

            // 0 to 1: first the plug moves, then the bar fills
            property real moved: 0
            property real filled: root.plugged ? 0 : 1
            readonly property bool joined: root.plugged && moved === 1
            readonly property int gap: Math.round((root.plugged ? 1 - moved : moved) * 6) // cells between plug and socket
            readonly property color wire: joined ? Theme.accent : Theme.dim

            screen: Theme.laptop
            exclusiveZone: 0
            implicitWidth: frame.width
            implicitHeight: frame.height
            color: Theme.ground
            mask: Region {} // clicks go through
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "cave-osd"

            SequentialAnimation {
                running: true
                NumberAnimation { target: panel; property: "moved"; to: 1; duration: Prefs.moving ? 420 : 0; easing.type: root.plugged ? Easing.InCubic : Easing.OutCubic }
                NumberAnimation { target: panel; property: "filled"; to: 1; duration: Prefs.moving ? 800 : 0; easing.type: Easing.OutCubic }
            }

            Frame {
                id: frame
                cols: 54; rows: 11
                ink: root.plugged ? Theme.accent : Theme.line
                title: root.plugged ? "[ charger ]" : "[ on battery ]"
                titleInk: root.plugged ? Theme.accent : Theme.dim
            }
            T {
                x: Theme.x(4); y: Theme.y(2)
                text: Cells.big(String(Math.round(Power.percent * panel.filled)))
                color: root.plugged ? Theme.bright : Theme.text
            }
            Item { // room for 21 cells: the plug, up to 6 of air, the socket
                x: Theme.x(29); y: Theme.y(2)
                T { x: Theme.x(3 - Math.ceil(panel.gap / 2)); text: "   .--.\n~~~|" + (panel.joined ? "##|\n~~~|##|" : "  |=\n~~~|  |=") + "\n   '--'"; color: panel.wire }
                T { x: Theme.x(10 + Math.floor(panel.gap / 2)); text: panel.joined ? "--.\n##|~~~\n##|~~~\n--'" : ".--.\n:  |~~~\n:  |~~~\n'--'"; color: panel.wire }
                T { // sparks where they meet
                    x: Theme.x(7); y: Theme.y(-1)
                    visible: panel.joined && panel.filled < .85
                    text: panel.filled < .3 ? " \\|/\n" : panel.filled < .6 ? "* ' *" : "'   ."
                    color: Theme.bright
                }
            }
            Meter {
                x: Theme.x(4); y: Theme.y(8)
                nameCols: 0
                barCols: 38
                textCols: 5
                share: Power.percent / 100 * panel.filled
                ink: root.plugged ? Theme.accent : Words.batteryInk
                text: Power.percent + "%"
            }
            T {
                x: Theme.x(33); y: Theme.y(6)
                text: root.says
                color: Theme.dim
            }
        }
    }
}
