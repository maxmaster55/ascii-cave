// A panel: a frame of cols x rows characters on plain ground, with its titles. Rules and walls as in Cells.box().
// lit: it stands in the cave, which then draws the frame and throws its shadow.
import QtQuick
import qs.cave

Item {
    id: root

    property int cols
    property int rows
    property string title
    property var rules: []
    property var walls: []
    property color ink: Theme.line
    property color titleInk: Theme.dim
    property bool lit: false

    width: Theme.x(cols)
    height: Theme.y(rows)

    Rectangle {
        anchors.fill: parent
        color: Theme.ground
        visible: !box.drawn
    }
    Lit {
        id: box
        kind: root.lit ? "frame" : ""
        color: root.ink
        text: Cells.box(root.cols, root.rows, { title: root.title, rules: root.rules, walls: root.walls })
    }
    Repeater {
        model: [{ row: 0, title: root.title }, ...root.rules].filter(r => r.title)
        T {
            required property var modelData
            x: Theme.x((modelData.from ?? 0) + 3)
            y: Theme.y(modelData.row)
            text: modelData.title
            color: root.titleInk
        }
    }
}
