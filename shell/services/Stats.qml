// How busy the computer is, and what it is. Sizes are in GB.
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs

Singleton {
    id: root

    property int cpu: 0       // percent
    property int temp: 0      // C
    property real memUsed: 0
    property real memTotal: 1

    readonly property string system: (/^PRETTY_NAME="?([^"(]*)/m.exec(release.text())?.[1] ?? "").trim()
    readonly property string kernel: version.text().trim()
    property var disks: []    // { name, used, total }
    function readDisks() { df.running = true; } // call it when they come on screen

    FileView { id: release; path: "/etc/os-release"; blockLoading: true }
    FileView { id: version; path: "/proc/sys/kernel/osrelease"; blockLoading: true }

    // Only while somebody can see it: the desktop, the control centre or the settings.
    Timer {
        interval: Power.saver ? 10000 : 3000
        running: !Panels.locked && (!Niri.covered || Panels.control || Panels.settings)
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            stat.reload();
            memory.reload();
            sensor.reload();
            Power.readCard();
        }
    }

    property var before: null // the counters of the last reading
    FileView {
        id: stat
        path: "/proc/stat"
        onLoaded: {
            const t = text().split("\n")[0].trim().split(/\s+/).slice(1, 9).map(Number);
            const now = { all: t.reduce((a, b) => a + b, 0), idle: t[3] + t[4] };
            const all = now.all - (root.before?.all ?? 0);
            if (all > 0) root.cpu = Math.round(100 - (now.idle - (root.before?.idle ?? 0)) / all * 100);
            root.before = now;
        }
    }
    FileView {
        id: memory
        path: "/proc/meminfo"
        onLoaded: {
            const gb = name => Number(new RegExp(name + ":\\s+(\\d+)").exec(text())[1]) / 1048576;
            root.memTotal = gb("MemTotal");
            root.memUsed = gb("MemTotal") - gb("MemAvailable");
        }
    }

    FileView {
        id: sensor
        path: Machine.sensor
        onLoaded: root.temp = Math.round(Number(text()) / 1000)
    }
    Process {
        id: df
        command: ["df", "--local", "--block-size=1", "--output=source,target,used,size"]
        stdout: StdioCollector {
            onStreamFinished: root.disks = text.trim().split("\n").map(line => line.trim().split(/\s+/))
                .filter(([source, target], i, all) => source.startsWith("/dev/") && !target.startsWith("/boot") && all.findIndex(d => d[0] === source) === i)
                .map(([, target, used, size]) => ({
                name: target === "/" ? "system disk" : target,
                used: Math.round(used / 2 ** 30),
                total: Math.round(size / 2 ** 30)
            }))
        }
    }
}
