// The base of everything that can be pressed: with the pointer, or with Tab and then Enter or Space.
// Under the pointer or the keyboard it turns to dark letters on light ground; draw with shade(colour) to follow.
import QtQuick

Rectangle {
    id: root

    readonly property bool hot: enabled && (hover.hovered || activeFocus)
    signal pressed()

    function shade(ink) { return hot ? Theme.ground : ink; }

    height: Theme.cellH
    color: hot ? Theme.text : "transparent"
    activeFocusOnTab: true
    Keys.onReturnPressed: pressed()
    Keys.onSpacePressed: pressed()

    HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
    TapHandler { onTapped: root.pressed() }
}
