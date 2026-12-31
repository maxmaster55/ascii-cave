// A question with [ yes ] and [ no ], before something that cannot be taken back.
// ask() shows it and puts the keyboard on no. Hide what stands in its place while it is open.
import QtQuick

Row {
    id: root

    property string question
    property var action
    property Item from            // where the keyboard was
    readonly property bool open: question !== ""

    function ask(text, whenYes) {
        from = Window.activeFocusItem;
        action = whenYes;
        question = text;
        no.forceActiveFocus();
    }
    function close() {
        question = "";
        from?.forceActiveFocus();
    }

    visible: open
    spacing: Theme.x(2)
    Keys.onEscapePressed: close()
    Keys.onLeftPressed: yes.forceActiveFocus()
    Keys.onRightPressed: no.forceActiveFocus()

    T { text: root.question + "  " }
    Button {
        id: yes
        text: "yes"
        ink: Theme.accent
        onPressed: {
            root.close();
            root.action();
        }
    }
    Button { id: no; text: "no"; onPressed: root.close() }
}
