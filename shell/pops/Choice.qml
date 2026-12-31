// One row of a list that can be pressed: icon or mark, name, and a note at its end.
import QtQuick
import qs

Press {
    id: root

    property int cols: 40
    property string pic
    property int level: 9
    property string mark          // in place of an icon, for example (*)
    property string name
    property string note
    property bool on: false       // the one in use
    property bool busy: false
    readonly property int from: pic || mark ? 4 : 0
    readonly property int noteCols: note.length + (busy ? 4 : 0)

    width: Theme.x(cols)

    Icon { name: root.pic; visible: root.pic; level: root.level; ink: root.shade(root.on ? Theme.accent : Theme.text) }
    T { text: root.mark; color: root.shade(root.on ? Theme.accent : Theme.dim) }
    T {
        x: Theme.x(root.from)
        width: Math.min(Math.round(implicitWidth / Theme.cellW), root.cols - root.from - root.noteCols - 1) * Theme.cellW
        elide: Text.ElideRight
        text: root.name
        color: root.shade(root.on ? Theme.accent : Theme.text)
    }
    Campfire { x: Theme.x(root.cols - root.noteCols); visible: root.busy; small: true; ink: root.shade(Theme.accent) }
    T { x: Theme.x(root.cols - root.note.length); text: root.note; color: root.shade(Theme.dim) }
}
