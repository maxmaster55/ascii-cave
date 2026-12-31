// One icon from Icons.qml, as high as a row of text and as wide as two letters (the battery: three).
import QtQuick

Item {
    id: root

    property string name
    property int level: 9            // how much of the numbered marks is on
    property color ink: Theme.text
    property color fill: ink         // the numbered marks that are on
    property color dim: Theme.line   // the marks that are off
    readonly property var drawing: Icons.drawings[name] ?? { cols: 10, runs: [] }

    width: drawing.cols * 2
    height: Theme.cellH

    Repeater {
        model: root.drawing.runs
        Rectangle {
            required property var modelData
            readonly property string mark: modelData.mark
            x: modelData.x * 2
            y: modelData.y * 2
            width: modelData.length * 2
            height: 2
            color: mark === "#" ? root.ink : mark !== "+" && Number(mark) <= root.level ? root.fill : root.dim
        }
    }
}
