// The settings: a real window with the pages on the left and one of them on the right.
import QtQuick
import Quickshell
import qs

FloatingWindow {
    id: root

    readonly property var pages: [
        { name: "network", pic: "wifi", part: network },
        { name: "bluetooth", pic: "bluetooth", part: bluetooth },
        { name: "screen", pic: "screen", part: screenPage },
        { name: "sound", pic: "volume", part: sound },
        { name: "power", pic: "bolt", part: power },
        { name: "look", pic: "fire", part: look },
        { name: "keyboard", pic: "keyboard", part: keyboard },
        { name: "messages", pic: "bell", part: messages },
        { name: "this computer", pic: "laptop", part: laptop }
    ]
    readonly property var page: pages.find(p => p.name === Panels.page) ?? pages[0]
    Component { id: network; NetworkPage {} }
    Component { id: bluetooth; BluetoothPage {} }
    Component { id: screenPage; ScreenPage {} }
    Component { id: sound; SoundPage {} }
    Component { id: power; PowerPage {} }
    Component { id: look; LookPage {} }
    Component { id: keyboard; KeyboardPage {} }
    Component { id: messages; MessagesPage {} }
    Component { id: laptop; LaptopPage {} }

    function close() { Panels.settings = false; }

    title: "settings"
    implicitWidth: frame.width
    implicitHeight: frame.height
    minimumSize: Qt.size(frame.width, frame.height)
    maximumSize: minimumSize
    color: Theme.ground
    onClosed: close()

    Walk {
        id: walk
        anchors.fill: parent
        // one step back: from the search, then from the page to its name, then out
        onEscaped: {
            if (Find.on) field.text = "";
            else if (scroll.holds(Window.activeFocusItem)) names.itemAt(root.pages.findIndex(p => p.name === root.page.name)).forceActiveFocus();
            else root.close();
        }

        Frame {
            id: frame
            cols: 140
            rows: 45
            ink: Theme.accent
            title: "[ settings ]"
            rules: [{ row: 41, from: 29 }]
            walls: [{ col: 29 }]

            Icon { x: Theme.x(3); y: Theme.y(2); name: "search"; ink: Theme.dim }
            Field {
                id: field
                x: Theme.x(6)
                y: Theme.y(2)
                cols: 21
                hint: "find a setting"
                onTextChanged: Find.text = text
                onAccepted: scroll.enter()
                Component.onCompleted: {
                    Find.text = "";
                    take();
                }
            }
            Column {
                x: Theme.x(1)
                y: Theme.y(4) + Theme.cellH / 2
                Repeater {
                    id: names
                    model: root.pages
                    Press {
                        id: name
                        required property var modelData
                        readonly property bool on: !Find.on && modelData.name === root.page.name
                        readonly property color ink: on || hot ? Theme.ground : Theme.text

                        // From the keyboard, opening a page also goes into it.
                        function open(enter) {
                            field.text = "";
                            Panels.page = modelData.name;
                            if (enter) scroll.enter();
                        }
                        width: Theme.x(28)
                        height: Theme.y(2)
                        color: hot ? Theme.text : on ? Theme.accent : "transparent"
                        onPressed: open(activeFocus)
                        Keys.onRightPressed: open(true)
                        Icon { x: Theme.x(2); y: Theme.cellH / 2; name: name.modelData.pic; ink: name.ink }
                        T { x: Theme.x(6); y: Theme.cellH / 2; text: name.modelData.name; color: name.ink }
                    }
                }
            }

            T { x: Theme.x(33); y: Theme.y(2); text: Find.on ? "found" : root.page.name; color: Theme.accent; font.bold: true }
            Scroll {
                id: scroll
                x: Theme.x(33)
                y: Theme.y(4)
                width: Theme.x(104)
                height: Theme.y(36)
                spacing: Theme.cellH
                Repeater {
                    id: parts
                    model: Find.on ? root.pages : [root.page]
                    onModelChanged: scroll.first = 0
                    Loader {
                        required property var modelData
                        sourceComponent: modelData.part
                        visible: item?.any ?? false
                    }
                }
            }
            T {
                x: Theme.x(33)
                y: Theme.y(4)
                visible: Find.on && !Array.from({ length: parts.count }, (_, i) => parts.itemAt(i)?.item?.any).some(Boolean)
                text: 'No setting is called "' + Find.needle.slice(0, 40) + '".'
                color: Theme.dim
            }

            T { x: Theme.x(33); y: Theme.y(43); text: "Changes work right away."; color: Theme.dim }
            Hints { x: Theme.x(137) - width; y: Theme.y(43); keys: [["up down", "move"], ["left right", "change"], ["enter", "choose"], ["esc", "back"]] }
            Button { x: Theme.x(137) - width; color: hot ? Theme.text : Theme.ground; text: "x"; ink: Theme.dim; onPressed: root.close() }
        }
    }
}
