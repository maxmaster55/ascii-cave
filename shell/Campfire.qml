// A tiny fire for where the user has to wait: 5 x 3 letters, or 3 in one row when it is small. It burns only while it
// is on screen.
import QtQuick
import qs.services

Item {
    id: root

    property bool small: false
    property color ink: Theme.accent
    property int beat: 0
    readonly property var flames: small ? [")*(", "(^)", ")#(", "(*)"] : ["  )\n ( )", "  (\n ) (", " (\n ) )", "   )\n ( ("]

    width: Theme.x(small ? 3 : 5)
    height: Theme.y(small ? 1 : 3)

    T { text: root.flames[root.beat % 4]; color: root.ink }
    T { y: Theme.y(2); visible: !root.small; text: "(_ _)"; color: root.ink }
    T { x: Theme.x(2); y: Theme.y(2); visible: !root.small; text: "#%*#"[root.beat % 4]; color: Theme.bright }

    Timer { interval: 140; repeat: true; running: root.visible && Power.lively; onTriggered: root.beat++ }
}
