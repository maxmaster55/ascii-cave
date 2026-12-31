// One setting. words is what "find a setting" looks at, together with the name of the page; shown can hide it.
import QtQuick
import qs

Item {
    readonly property int noteCol: 40 // where values and notes start
    property string words
    property bool shown: true
    readonly property bool fits: shown && Find.has(words + " " + (parent?.name ?? ""))
    visible: fits
    width: Theme.x(104)
    height: childrenRect.height
}
