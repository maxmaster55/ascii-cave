// A row of text: icon, name, a note, and buttons at its end. busy: a small fire burns before the note.
// ask() puts a yes/no question in place of note and buttons.
import QtQuick
import qs

Entry {
    id: root

    property string name
    property string note
    property color noteInk: Theme.dim
    property string pic
    property bool busy: false
    property alias level: icon.level
    property alias buttons: row.data
    property bool plain: true     // false: something else stands where the note is
    function ask(question, action) { ask.ask(question, action); }

    words: name + " " + note

    Icon { id: icon; name: root.pic; visible: root.pic }
    T {
        readonly property int col: root.pic ? 4 : 0
        x: Theme.x(col)
        width: Theme.x(root.noteCol - 2 - col)
        elide: Text.ElideRight
        text: root.name
    }
    Campfire { x: Theme.x(root.noteCol); visible: root.busy && remark.visible; small: true }
    T {
        id: remark
        x: Theme.x(root.noteCol + (root.busy ? 4 : 0))
        width: root.width - x - row.width - Theme.x(2)
        elide: Text.ElideRight
        visible: root.plain && !ask.open
        text: root.note
        color: root.noteInk
    }
    Row { id: row; x: root.width - width; visible: !ask.open; spacing: Theme.x(2) }
    Ask { id: ask; x: Theme.x(root.noteCol) }
}
