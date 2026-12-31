// The keys a panel knows: enter open    esc close
import QtQuick

Row {
    id: root
    property var keys: []         // [[key, what it does]]
    spacing: Theme.x(4)
    Repeater {
        model: root.keys
        Row {
            required property var modelData
            spacing: Theme.cellW
            T { text: modelData[0] }
            T { text: modelData[1]; color: Theme.dim }
        }
    }
}
