// The menu of a tray item, below the bar. A submenu takes the place of its parent, with a way back on top.
import QtQuick
import Quickshell

PopupWindow {
    id: root

    property var path: [] // the open menu and those above it

    function show(menu, x) {
        path = [menu];
        anchor.rect.x = x;
        visible = true;
    }

    readonly property var entries: opener.children?.values ?? []
    readonly property var rows: [...(path.length > 1 ? [null] : []), ...entries]
    readonly property int textCols: Math.max(16, Math.min(50, ...entries.map(e => label(e).length)))

    // null stands for the way back
    function label(entry) {
        if (!entry) return "< back";
        const check = entry.buttonType === QsMenuButtonType.None ? "" : entry.checkState === Qt.Unchecked ? "[ ] " : "[x] ";
        return check + entry.text.replace(/_(?!_)/g, "") + (entry.hasChildren ? " >" : ""); // without the marks for Alt keys
    }
    function press(entry) {
        if (!entry) path = path.slice(0, -1);
        else if (entry.hasChildren) path = [...path, entry];
        else {
            entry.triggered();
            visible = false;
        }
    }

    onVisibleChanged: if (!visible) path = []
    anchor.rect.y: Theme.y(2)
    grabFocus: true
    color: Theme.ground
    implicitWidth: frame.width
    implicitHeight: frame.height

    QsMenuOpener { id: opener; menu: root.path[root.path.length - 1] ?? null }

    Frame {
        id: frame
        cols: root.textCols + 4
        rows: Math.max(1, root.rows.length) + 2
        ink: Theme.accent
    }
    Column {
        x: Theme.cellW
        y: Theme.cellH
        Repeater {
            model: root.rows
            Press {
                id: row
                required property var modelData
                readonly property bool line: modelData?.isSeparator ?? false
                width: Theme.x(root.textCols + 2)
                enabled: !line && (modelData?.enabled ?? true)
                onPressed: root.press(modelData)
                T {
                    x: Theme.cellW
                    width: Theme.x(root.textCols)
                    elide: Text.ElideRight
                    text: row.line ? "-".repeat(root.textCols) : root.label(row.modelData)
                    color: row.shade(row.enabled ? Theme.text : Theme.faint)
                }
            }
        }
    }
}
