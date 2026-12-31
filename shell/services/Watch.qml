// A command that runs as long as the shell and reports something in lines. If it ends, it is started again.
import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: root

    property alias command: process.command
    signal line(string text)

    Process {
        id: process
        running: true
        stdout: SplitParser { onRead: text => root.line(text) }
        onExited: again.start()
    }
    Timer { id: again; interval: 2000; onTriggered: process.running = true }
}
