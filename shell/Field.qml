// One line of text to type in, with a hint while it is empty.
import QtQuick

Rectangle {
    id: root

    property alias text: input.text
    property alias hint: hint.text
    property bool secret: false
    property int cols: 20
    signal accepted()

    function take() { input.forceActiveFocus(); }

    width: Theme.x(cols)
    height: Theme.cellH
    color: input.activeFocus ? Theme.raised : "transparent"

    T { id: hint; color: Theme.mute; visible: !input.text }
    TextInput {
        id: input
        anchors.fill: parent
        topPadding: hint.topPadding
        font: hint.font
        renderType: hint.renderType
        color: Theme.text
        selectionColor: Theme.text
        selectedTextColor: Theme.ground
        selectByMouse: true
        clip: true
        activeFocusOnTab: true
        echoMode: root.secret ? TextInput.Password : TextInput.Normal
        passwordCharacter: "*"
        cursorDelegate: Rectangle { width: 2; color: Theme.text; visible: input.activeFocus }
        onAccepted: root.accepted()
    }
}
