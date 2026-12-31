// A column that may be longer than its place. The wheel moves it by whole rows, and it follows the keyboard.
// How far down it is shows in the second column to its right.
import QtQuick

Item {
    id: root

    default property alias content: column.data
    property alias spacing: column.spacing
    readonly property int rows: Math.floor(height / Theme.cellH)
    readonly property int allRows: Math.ceil(column.height / Theme.cellH)
    readonly property int last: Math.max(0, allRows - rows)
    property int first: 0         // the first row on screen
    property int turned: 0        // a touchpad turns the wheel in small parts
    readonly property Item focused: Window.activeFocusItem

    function holds(item) {
        while (item && item !== column) item = item.parent;
        return item === column;
    }
    // The keyboard goes to the first thing in it.
    function enter() {
        const item = column.nextItemInFocusChain();
        if (holds(item)) item.forceActiveFocus();
    }
    function show(row, count) { first = Math.max(0, Math.min(last, Math.max(row + count - rows, Math.min(first, row)))); }

    onLastChanged: first = Math.min(first, last)
    onFocusedChanged: if (holds(focused)) show(Math.floor(focused.mapToItem(column, 0, 0).y / Theme.cellH), Math.ceil(focused.height / Theme.cellH))

    Item {
        anchors.fill: parent
        clip: true
        Column { id: column; y: -Theme.y(root.first); width: parent.width }
    }
    T {
        readonly property int size: Math.max(1, Math.round(root.rows * root.rows / root.allRows))
        x: root.width + Theme.cellW
        y: Theme.y(Math.round(root.first / Math.max(1, root.last) * (root.rows - size)))
        visible: root.last > 0
        text: Array(size).fill("#").join("\n")
        color: Theme.faint
    }
    WheelHandler {
        onWheel: e => {
            root.turned += e.angleDelta.y;
            const rows = Math.trunc(root.turned / 40);
            root.turned -= rows * 40;
            root.show(root.first - rows, root.rows);
        }
    }
}
