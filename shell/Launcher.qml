// Finds an app by name and starts it.
import QtQuick
import Quickshell
import qs.services
import qs.cave

Sheet {
    id: root

    name: "launcher"
    panel: frame

    readonly property string needle: field.text.trim().toLowerCase()
    readonly property var found: {
        const used = Prefs.used ?? {};
        // names that start with the letters first, then names that hold them, then descriptions; the most used on top
        return DesktopEntries.applications.values.map(entry => {
            const name = entry.name.toLowerCase(), about = entry.genericName || entry.comment || "";
            const more = [about, entry.comment, ...(entry.keywords ?? [])].join(" ").toLowerCase();
            const rank = name.startsWith(needle) ? 0 : name.includes(needle) ? 1 : more.includes(needle) ? 2 : 3;
            return { entry, name, about, rank, used: used[entry.id] ?? 0 };
        }).filter(a => a.rank < 3).sort((a, b) => a.rank - b.rank || b.used - a.used || a.name.localeCompare(b.name));
    }
    readonly property var chosen: found[list.currentIndex] ?? null

    // niri starts the app, not the shell: so it lives on when the shell restarts and gets none of its variables.
    function open(app) {
        if (!app) return;
        const { id, command, runInTerminal, workingDirectory } = app.entry;
        Prefs.used = Object.assign({}, Prefs.used, { [id]: app.used + 1 });
        Niri.action(["spawn", "--", ...(workingDirectory ? ["env", "-C", workingDirectory] : []), ...(runInTerminal ? [Quickshell.env("TERMINAL") || "kitty", "-e"] : []), ...command]);
        close();
    }
    function picture(icon) {
        if (!icon) return "";
        return icon.startsWith("/") ? "file://" + icon : Quickshell.iconPath(icon, true);
    }
    onFoundChanged: {
        list.currentIndex = 0;
        list.positionViewAtBeginning();
    }

    Frame {
        id: frame
        x: Theme.x(Math.floor((root.width / Theme.cellW - cols) / 2))
        y: Theme.y(9)
        cols: 100
        rows: 24
        ink: Theme.accent
        title: "[ run ]"
        rules: [{ row: 4, to: 64 }, { row: 20 }]
        walls: [{ col: 64, to: 20 }]

        T { x: Theme.x(3); y: Theme.y(2); text: ">"; color: Theme.accent }
        Field {
            id: field
            x: Theme.x(5)
            y: Theme.y(2)
            cols: 46
            color: "transparent"
            hint: "type a name"
            onAccepted: root.open(root.chosen)
            Keys.onDownPressed: list.incrementCurrentIndex()
            Keys.onUpPressed: list.decrementCurrentIndex()
            Keys.onPressed: e => {
                const page = { [Qt.Key_PageDown]: list.fits, [Qt.Key_PageUp]: -list.fits }[e.key];
                if (!page) return;
                list.currentIndex = Math.max(0, Math.min(list.count - 1, list.currentIndex + page));
                e.accepted = true;
            }
            Component.onCompleted: take()
        }
        T {
            x: Theme.x(62) - width
            y: Theme.y(2)
            visible: list.count > list.fits
            text: list.currentIndex + 1 + " of " + list.count
            color: Theme.dim
        }

        ListView {
            id: list
            readonly property int fits: 14
            x: Theme.x(2)
            y: Theme.y(5)
            width: Theme.x(61)
            height: Theme.y(fits)
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            snapMode: ListView.SnapToItem
            keyNavigationWraps: true
            highlightFollowsCurrentItem: false
            model: root.found
            onCurrentIndexChanged: positionViewAtIndex(currentIndex, ListView.Contain)
            delegate: Rectangle {
                id: app
                required property var modelData
                required property int index
                readonly property bool on: ListView.isCurrentItem
                readonly property int at: root.needle ? modelData.name.slice(0, 22).indexOf(root.needle) : -1

                width: list.width
                height: Theme.cellH
                color: on ? Theme.accent : hover.hovered ? Theme.raised : "transparent"
                T { x: Theme.x(1); width: Theme.x(23); elide: Text.ElideRight; text: app.modelData.name; color: app.on ? Theme.ground : Theme.text }
                T { x: Theme.x(1 + app.at); visible: app.at >= 0 && !app.on; text: root.needle; color: Theme.accent }
                T {
                    x: Theme.x(26)
                    width: Theme.x(34)
                    elide: Text.ElideRight
                    text: app.modelData.about
                    color: app.on ? Theme.ground : Theme.dim
                }
                HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
                TapHandler { onTapped: root.open(app.modelData) }
            }
        }
        T {
            x: Theme.x(3)
            y: Theme.y(5)
            visible: !list.count
            text: root.needle ? 'Nothing here is called "' + root.needle.slice(0, 32) + '".' : "No apps found."
            color: Theme.dim
        }

        AsciiIcon { x: Theme.x(69); y: Theme.y(3); source: root.picture(root.chosen?.entry.icon) }
        T {
            x: Theme.x(65 + Math.floor((34 - text.length) / 2))
            y: Theme.y(18)
            text: (root.chosen?.name ?? "").slice(0, 32)
        }
        Hints { x: Theme.x(3); y: Theme.y(22); keys: [["enter", "open"], ["up down", "choose"], ["esc", "close"]] }
    }
}
