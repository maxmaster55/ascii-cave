// Words that both the control centre and the settings use.
pragma Singleton
import QtQuick
import Quickshell
import qs.services

Singleton {
    readonly property var profiles: ({
        "power saver": "Saves the most. The fire stands still.",
        "balanced": "For every day. The fire moves.",
        "performance": "As fast as it can, also on battery."
    })
    readonly property string battery: !Power.percent ? "no battery" : ({ charging: "charging", full: "full", resting: "resting at the limit", discharging: "on battery" })[Power.status] ?? ""
    readonly property color batteryInk: Power.percent <= 15 && !Power.charging ? Theme.warn : Theme.accent

    // 09:05 PM, or 21:05
    function clock(date) { return Qt.formatDateTime(date, Prefs.clock24 ? "HH:mm" : "hh:mm AP"); }
    // 9000 -> 2 h 30 min
    function span(seconds) {
        const h = Math.floor(seconds / 3600), m = Math.floor(seconds / 60) % 60;
        return (h ? h + " h " : "") + m + " min";
    }
    // 62 -> 1:02, 3723 -> 1:02:03
    function time(seconds) {
        const h = Math.floor(seconds / 3600), m = Math.floor(seconds / 60) % 60, s = String(Math.floor(seconds) % 60).padStart(2, "0");
        return h ? h + ":" + String(m).padStart(2, "0") + ":" + s : m + ":" + s;
    }
}
