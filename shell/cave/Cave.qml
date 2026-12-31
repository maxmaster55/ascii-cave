// The living cave, as large as a Stage; sleeping: the lock screen's version. Plain ground when the wallpaper
// is plain or the shaders do not work.
import QtQuick
import qs

Item {
    id: root

    property bool sleeping: false
    property bool failed: false

    width: Theme.x(192)
    height: Theme.y(54)

    Rectangle { anchors.fill: parent; color: Theme.ground }
    HoverHandler { id: hand }
    Loader {
        active: Scene.world !== "" && !root.failed && Prefs.wallpaper !== "plain"
        sourceComponent: Living {
            sleeping: root.sleeping
            running: root.sleeping || !Panels.locked // behind the lock the desktop's cave rests
            pointer: hand
            onFailed: root.failed = true
        }
    }
}
