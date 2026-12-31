// A panel over everything, closed by Esc or a click beside it. Its Frame goes inside and into the property panel.
import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: root

    property string name     // its switch in Panels
    property Item panel
    default property alias content: walk.data
    function close() { Panels[name] = name === "pop" ? "" : false; }

    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    WlrLayershell.namespace: "cave-" + name

    MouseArea {
        anchors.fill: parent
        onClicked: e => { if (!root.panel.contains(mapToItem(root.panel, e.x, e.y))) root.close(); }
    }
    Walk {
        id: walk
        anchors.fill: parent
        onEscaped: root.close()
    }
}
