// The cave is a stage of 192 x 54 letters, a 1920 x 1080 screen. On another screen it grows or shrinks to fit: a bit
// more in one direction where the shape differs a little, and with plain ground beside it where it differs a lot.
import QtQuick
import qs

FocusScope {
    id: root

    readonly property real wide: (Window.window?.width || width) / width
    readonly property real high: (Window.window?.height || height) / height
    readonly property real most: 1.15 * Math.min(wide, high)

    width: Theme.x(192)
    height: Theme.y(54)
    // Not x, y and scale: Lit counts those to find its cell.
    transform: [
        Scale { id: size; xScale: Math.min(root.wide, root.most); yScale: Math.min(root.high, root.most) },
        Translate { x: root.width * (root.wide - size.xScale) / 2; y: root.height * (root.high - size.yScale) / 2 }
    ]
}
