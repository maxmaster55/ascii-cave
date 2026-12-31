// The keyboard in a panel: down and up go to the next and the last thing that can be pressed, like Tab.
import QtQuick

FocusScope {
    signal escaped()

    function step(forward) { Window.activeFocusItem?.nextItemInFocusChain(forward).forceActiveFocus(); }

    focus: true
    Keys.onDownPressed: step(true)
    Keys.onUpPressed: step(false)
    Keys.onEscapePressed: escaped()
}
