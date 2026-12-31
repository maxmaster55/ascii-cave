// New messages in a corner of the screen, newest first. The service takes them off again when their time is over.
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.services

Scope {
    id: root

    readonly property var shown: Notifs.toasts.filter(m => !Notifs.dnd || m.critical).slice(0, 5)
    readonly property bool atBottom: Prefs.toastPlace.startsWith("bottom")
    readonly property bool atLeft: Prefs.toastPlace.endsWith("left")

    LazyLoader {
        active: root.shown.length > 0 && !Panels.locked

        PanelWindow {
            anchors { top: !root.atBottom; bottom: root.atBottom; left: root.atLeft; right: !root.atLeft }
            margins { top: Theme.cellH; bottom: Theme.cellH; left: Theme.x(2); right: Theme.x(2) }
            exclusiveZone: 0
            implicitWidth: list.width
            implicitHeight: Math.max(1, list.height)
            color: "transparent"
            mask: Region { item: list }
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "cave-toasts"

            Column {
                id: list
                spacing: Theme.cellH
                Repeater {
                    model: root.shown

                    Frame {
                        id: toast

                        required property var modelData
                        readonly property var lines: (modelData.text ?? "").split("\n")
                        readonly property var actions: (modelData.actions ?? []).slice(0, 3)

                        cols: 45
                        rows: first.lineCount + (more.text ? more.lineCount : 0) + (actions.length ? 4 : 2)
                        ink: modelData.critical ? Theme.warn : Theme.accent
                        titleInk: ink
                        title: "[ " + (modelData.app || "message").slice(0, 28) + " ]"

                        component Part: T {
                            x: Theme.x(3)
                            width: Theme.x(toast.cols - 6)
                            height: Theme.y(maximumLineCount) // all the room it may take, so that it can wrap
                            wrapMode: Text.Wrap
                            elide: Text.ElideRight
                        }
                        Part { id: first; y: Theme.cellH; maximumLineCount: 2; text: toast.lines[0] }
                        Part { id: more; y: Theme.y(1 + first.lineCount); maximumLineCount: 4; text: toast.lines.slice(1).join("\n"); color: Theme.dim }
                        Rectangle { // a gap in the frame for the button
                            x: toast.width - width - Theme.x(3)
                            width: close.width
                            height: close.height
                            color: Theme.ground
                            Button { id: close; text: "x"; ink: Theme.dim; onPressed: Notifs.dismiss(toast.modelData.id) }
                        }
                        Row {
                            x: toast.width - width - Theme.x(3)
                            y: Theme.y(toast.rows - 2)
                            spacing: Theme.x(2)
                            Repeater {
                                model: toast.actions
                                Button {
                                    required property var modelData
                                    // three of them with their brackets and gaps fill the row
                                    text: (modelData.text || "open").slice(0, toast.actions.length > 2 ? 7 : 13)
                                    ink: Theme.accent
                                    onPressed: Notifs.act(toast.modelData.id, modelData.id)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
