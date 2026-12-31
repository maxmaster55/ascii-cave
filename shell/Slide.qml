// A bar that sets a whole number: click, drag, wheel or arrow keys.
// moved() comes at most ten times a second while it changes, and once more with the last value.
import QtQuick

Rectangle {
    id: root

    property alias name: meter.name
    property alias pic: meter.pic
    property alias level: meter.level
    property alias nameCols: meter.nameCols
    property alias nameInk: meter.nameInk
    property alias barCols: meter.barCols
    property alias textCols: meter.textCols
    property int value
    property int min: 0
    property int max: 100
    property int step: 5          // the wheel and the arrow keys
    property string unit: "%"
    signal moved(int value)

    property bool held: false     // shows the wanted value until the real one has followed
    property int wanted
    property int sent
    property real turned: 0       // a touchpad turns the wheel in many small parts of a step
    readonly property int shown: held ? wanted : value

    function want(v) {
        wanted = Math.max(min, Math.min(max, Math.round(v)));
        held = true;
        if (!pause.running) send();
    }
    function send() {
        sent = wanted;
        pause.restart();
        patience.restart();
        moved(sent);
    }
    function letGo() { if (!mouse.pressed && value === wanted) held = false; }
    onValueChanged: letGo()

    width: meter.width
    height: meter.height
    color: activeFocus ? Theme.raised : "transparent"
    activeFocusOnTab: true
    Keys.onRightPressed: want(shown + step)
    Keys.onLeftPressed: want(shown - step)

    Meter {
        id: meter
        textCols: 4
        share: (root.shown - root.min) / (root.max - root.min)
        text: root.shown + root.unit
    }
    MouseArea {
        id: mouse
        // the bar with its brackets, so that both ends are easy to hit
        x: Theme.x(meter.nameCols)
        width: Theme.x(meter.barCols + 2)
        height: parent.height
        cursorShape: Qt.PointingHandCursor
        preventStealing: true
        function take(x) { root.want(root.min + (x - Theme.cellW) / Theme.x(meter.barCols) * (root.max - root.min)); }
        onPressed: e => take(e.x)
        onPositionChanged: e => take(e.x)
        onReleased: {
            root.letGo();
            patience.restart();
        }
        onWheel: e => {
            root.turned += e.angleDelta.y / 120;
            const steps = Math.trunc(root.turned);
            root.turned -= steps;
            if (steps) root.want(root.shown + steps * root.step);
        }
    }
    Timer {
        id: pause
        interval: 100
        onTriggered: if (root.sent !== root.wanted) root.send()
    }
    Timer {
        id: patience // the real value may never become the wanted one
        interval: 1000
        onTriggered: if (!mouse.pressed) root.held = false
    }
}
