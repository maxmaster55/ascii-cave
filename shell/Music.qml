// Bars that follow the sound, one letter each: cava measures it (cava.conf) and runs only while something plays.
// As wide as the bars with a blank on both sides; zero while there are none.
import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

Rectangle {
    id: root

    property bool wanted: true
    property var levels: []          // 0 to 7 for each bar
    readonly property int hot: 5     // from here on a bar glows

    function letters(from, to) { return levels.map(v => v >= from && v <= to ? ".:-=+*#@"[v] : " ").join(""); }

    width: levels.length ? Theme.x(levels.length + 2) : 0
    height: Theme.cellH
    visible: width > 0
    color: Theme.ground

    T { x: Theme.cellW; text: root.letters(0, root.hot - 1); color: Theme.accent }
    T { x: Theme.cellW; text: root.letters(root.hot, 7); color: Theme.bright }

    Process {
        running: root.wanted && Media.playing && Power.lively && !Panels.locked
        command: ["cava", "-p", Quickshell.shellPath("cava.conf")]
        stdout: SplitParser { onRead: line => root.levels = line.split(";").slice(0, -1).map(Number) }
        onRunningChanged: if (!running) root.levels = []
    }
}
