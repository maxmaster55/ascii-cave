// Brightness of the screen, 1 to 100, and its warmer colours at night.
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs

Singleton {
    id: root

    readonly property string folder: Machine.backlight
    readonly property bool can: folder !== ""
    property int percent: 0

    function set(value) {
        percent = Math.max(1, Math.min(100, value)); // at once: the next turn of the wheel counts from here
        Quickshell.execDetached(["brightnessctl", "--quiet", "--class=backlight", "set", percent + "%"]);
    }

    FileView { id: most; path: root.can ? root.folder + "max_brightness" : ""; blockLoading: true; printErrors: false }
    FileView {
        id: now
        path: root.can ? root.folder + "brightness" : ""
        printErrors: false
        onLoaded: root.percent = Math.round(Number(text()) / Number(most.text()) * 100)
    }
    // The kernel announces every change, whoever made it.
    Watch {
        command: ["udevadm", "monitor", "--udev", "--subsystem-match=backlight"]
        onLine: now.reload()
    }

    // wlsunset takes the time of sunset from the place, or fixed times when there is none. It reads its settings only
    // at the start.
    readonly property var warmer: {
        const when = Prefs.lat || Prefs.lon ? ["-l", Prefs.lat.toFixed(1), "-L", Prefs.lon.toFixed(1)] : ["-S", "06:30", "-s", "19:00"];
        return ["wlsunset", "-T", "6500", "-t", String(6000 - Prefs.warmth * 35), ...when];
    }
    readonly property bool night: Prefs.night
    onWarmerChanged: { sunset.running = false; settle.restart(); }
    onNightChanged: { sunset.running = false; settle.restart(); }
    Timer {
        id: settle
        interval: 300
        running: true
        onTriggered: {
            sunset.command = root.warmer;
            sunset.running = root.night;
        }
    }
    Process { id: sunset }
}
