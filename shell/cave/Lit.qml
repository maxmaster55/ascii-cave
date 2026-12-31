// Text that belongs to the cave: the shaders light it and let it move. Without them it is plain text.
//   kind  frame: a panel, throws a shadow     solid: big letters the fire shines on     glow: letters that shimmer
//         wave: moving bars for the music     stars: letters that twinkle               empty: always plain text
// It must stand on a whole cell of the window.
import QtQuick
import qs

T {
    id: root

    property string kind
    readonly property bool inCave: kind !== "" && visible
    readonly property var host: Window.window
    readonly property bool drawn: kind !== "" && Scene.windows.includes(host) // the cave draws it
    readonly property point place: { // in the window; follows every item it stands in
        let x = 0, y = 0;
        for (let i = root; i; i = i.parent) { x += i.x; y += i.y; }
        return Qt.point(x, y);
    }

    opacity: drawn ? 0 : 1
    onInCaveChanged: inCave ? Scene.add(root) : Scene.remove(root)
    onKindChanged: Scene.changed()
    onTextChanged: Scene.changed()
    onColorChanged: Scene.changed()
    onPlaceChanged: Scene.changed()
    onHostChanged: Scene.changed()
    Component.onDestruction: Scene.remove(root)
}
