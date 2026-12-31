// The title of a group, with a line to the end of the row.
import QtQuick
import qs

Entry {
    id: root
    property string text
    property bool here: true
    shown: here && !Find.on
    T { text: root.text; color: Theme.dim }
    T { x: Theme.x(root.text.length + 1); text: "-".repeat(103 - root.text.length); color: Theme.line }
}
