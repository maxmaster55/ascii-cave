// [ text ], in one colour.
import QtQuick

Press {
    id: root

    property string text
    property color ink: Theme.text

    width: label.width

    T {
        id: label
        text: "[ " + root.text + " ]"
        color: root.shade(root.ink)
    }
}
