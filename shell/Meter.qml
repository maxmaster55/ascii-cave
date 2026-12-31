// A bar that shows a value: icon name [#####.....] text
import QtQuick
import qs.cave

Item {
    id: root

    property string name
    property string pic
    property alias level: icon.level
    property int nameCols: 14
    property int barCols: 32
    property real share           // 0 to 1
    property string text
    property int textCols: 0      // the text ends after this many characters; 0: it follows after two blanks
    property color ink: Theme.accent
    property color nameInk: Theme.dim
    property color textInk: Theme.text
    property color edge: Theme.text
    property bool lit: false      // it stands in the cave, which lets the filled part shimmer
    readonly property var parts: Cells.bar(share, barCols)

    width: Theme.x(nameCols + barCols + 2 + (textCols || text.length + 2))
    height: Theme.cellH

    Icon { id: icon; name: root.pic; visible: root.pic; ink: root.nameInk }
    T { x: Theme.x(root.pic ? 3 : 0); text: root.name; color: root.nameInk }
    T { x: Theme.x(root.nameCols); text: "[" + " ".repeat(root.barCols) + "]"; color: root.edge }
    Lit { x: Theme.x(root.nameCols + 1); kind: root.lit ? "glow" : ""; text: root.parts[0]; color: root.ink }
    T { x: Theme.x(root.nameCols + 1 + root.parts[0].length); text: root.parts[1]; color: Theme.faint }
    T { x: root.textCols ? root.width - width : Theme.x(root.nameCols + root.barCols + 4); text: root.text; color: root.textInk }
}
