// One of several: name, then (*) one  ( ) two, side by side or below each other. Left and right move between them.
import QtQuick

Row {
    id: root

    property string name
    property int nameCols: name ? 40 : 0
    property var options: []      // the names
    property var inks: ({})       // { option: its own colour }
    property string value
    property int gap: 4           // blanks between two options
    property bool down: false     // below each other, for long names
    signal picked(string option)

    T { width: Theme.x(root.nameCols); text: root.name }
    Grid {
        columns: root.down ? 1 : root.options.length
        columnSpacing: Theme.x(root.gap)
        Repeater {
            id: all
            model: root.options
            Press {
                id: option
                required property string modelData
                required property int index
                readonly property bool on: modelData === root.value
                width: label.width
                onPressed: root.picked(modelData)
                Keys.onRightPressed: all.itemAt(index + 1)?.forceActiveFocus()
                Keys.onLeftPressed: all.itemAt(index - 1)?.forceActiveFocus()
                T {
                    id: label
                    text: (option.on ? "(*) " : "( ) ") + option.modelData
                    color: option.shade(root.inks[option.modelData] ?? (option.on ? Theme.accent : Theme.text))
                }
            }
        }
    }
}
