// A switch: [x] icon name, then its note. The note stands at the end of the row behind a line of dots,
// or at column noteCol when that is set. A note that is too long is cut. busy: a small fire burns before the note.
import QtQuick

Press {
    id: root

    property string name
    property string note
    property string pic
    property bool on: false
    property bool busy: false
    property int cols: 52
    property int noteCol: 0
    signal flipped(bool on)

    readonly property int nameCol: pic ? 7 : 4
    readonly property int fireCols: busy ? 4 : 0
    readonly property string shortNote: note.slice(0, cols - (noteCol || nameCol + name.length + 4) - fireCols)
    readonly property int noteAt: (noteCol ? noteCol + fireCols : cols - shortNote.length)

    width: Theme.x(cols)
    onPressed: flipped(!on)

    T { text: root.on ? "[x]" : "[ ]"; color: root.shade(root.on ? Theme.accent : Theme.dim) }
    Icon { x: Theme.x(4); name: root.pic; visible: root.pic; ink: root.shade(root.on ? Theme.accent : Theme.dim) }
    T { x: Theme.x(root.nameCol); text: root.name; color: root.shade(Theme.text) }
    T {
        readonly property int from: root.nameCol + root.name.length + 1
        visible: root.note && !root.noteCol
        x: Theme.x(from)
        text: ".".repeat(Math.max(0, root.noteAt - root.fireCols - 1 - from))
        color: root.shade(Theme.faint)
    }
    Campfire { x: Theme.x(root.noteAt - root.fireCols); visible: root.busy; small: true; ink: root.shade(Theme.accent) }
    T { x: Theme.x(root.noteAt); text: root.shortNote; color: root.shade(Theme.dim) }
}
