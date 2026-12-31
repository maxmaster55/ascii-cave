// The messages so far, newest first, with their buttons.
import QtQuick
import Quickshell
import qs.services

Scroll {
    id: root

    property int cols

    Component.onCompleted: Notifs.seen()
    Connections { target: Notifs; function onHistoryChanged() { Notifs.seen(); } }

    width: Theme.x(cols)
    spacing: Theme.cellH
    Repeater {
        // by id, so that a new message leaves the others and the keyboard where they are
        model: ScriptModel { values: Notifs.history.map(m => m.id) }
        Item {
            id: note
            required property var modelData
            readonly property var message: Notifs.history.find(m => m.id === modelData) ?? { app: "", at: "", text: "", actions: [] }
            width: Theme.x(root.cols)
            height: words.height
            T { id: app; text: note.message.app.slice(0, root.cols - 20); color: note.message.critical ? Theme.warn : Theme.accent }
            T { x: app.width + Theme.x(2); text: note.message.at; color: Theme.dim }
            Button { x: parent.width - width; text: "x"; ink: Theme.dim; onPressed: Notifs.dismiss(note.modelData) }
            Column {
                id: words
                topPadding: Theme.cellH
                T { width: Theme.x(root.cols); wrapMode: Text.Wrap; maximumLineCount: 6; text: note.message.text }
                Row {
                    spacing: Theme.cellW
                    Repeater {
                        model: note.message.actions
                        Button {
                            required property var modelData
                            text: modelData.text.slice(0, root.cols - 12)
                            ink: Theme.accent
                            onPressed: Notifs.act(note.modelData, modelData.id)
                        }
                    }
                }
            }
        }
    }
}
