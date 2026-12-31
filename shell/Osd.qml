// The small bar that shows the volume or brightness for a moment after it changed.
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.services

Scope {
    id: root

    property string kind // volume, light, or empty while nothing is shown

    function show(what) {
        if (starting.running || Panels.locked || Panels.control || Panels.settings || Panels.pop) return;
        kind = what;
        stay.restart();
    }

    Timer { id: starting; running: true; interval: 2000 } // the services find their first values
    Timer { id: stay; interval: 1500; onTriggered: root.kind = "" }
    Connections {
        target: Sound
        function onVolumeChanged() { root.show("volume"); }
        function onMutedChanged() { root.show("volume"); }
    }
    Connections {
        target: Light
        function onPercentChanged() { root.show("light"); }
    }

    LazyLoader {
        active: root.kind !== "" && !Panels.locked

        PanelWindow {
            id: osd

            readonly property bool sound: root.kind === "volume"
            readonly property bool muted: sound && Sound.muted
            readonly property int value: sound ? Sound.volume : Light.percent
            readonly property var icon: sound ? Icons.volume(Sound.volume, Sound.muted) : { name: "sun", level: 9 }

            anchors.bottom: true
            margins.bottom: Theme.y(4)
            exclusiveZone: 0
            implicitWidth: frame.width
            implicitHeight: frame.height
            color: Theme.ground
            mask: Region {} // clicks go through
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "cave-osd"

            Frame { id: frame; cols: 44; rows: 3; ink: Theme.accent }
            Meter {
                x: Theme.x(3); y: Theme.cellH
                pic: osd.icon.name
                level: osd.icon.level
                nameInk: Theme.text
                nameCols: 5
                barCols: 26
                textCols: 5
                share: osd.value / 100
                ink: osd.muted ? Theme.dim : Theme.accent
                text: osd.muted ? "muted" : osd.value + "%"
            }
        }
    }
}
