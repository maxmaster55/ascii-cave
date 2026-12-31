// Battery, power profile, the charge limit, the NVIDIA card, and going to sleep or off.
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import Quickshell.Wayland
import qs

Singleton {
    id: root

    readonly property int percent: Math.round(UPower.displayDevice.percentage * 100)
    readonly property string status: {  // charging, full, resting (held at the limit) or discharging
        switch (UPower.displayDevice.state) {
        case UPowerDeviceState.Charging: return "charging";
        case UPowerDeviceState.FullyCharged: return "full";
        case UPowerDeviceState.PendingCharge: return "resting";
        default: return unplugged ? "discharging" : "resting";
        }
    }
    readonly property bool charging: status === "charging"
    readonly property bool unplugged: UPower.onBattery // a property called onBattery would keep its first value
    readonly property string profile: names[PowerProfiles.profile] // power saver, balanced or performance
    readonly property bool saver: PowerProfiles.profile === PowerProfile.PowerSaver
    readonly property bool lively: Prefs.moving && !saver // small animations may run
    readonly property int health: Math.round(battery?.healthPercentage ?? 0) // percent of the battery's size when it was new
    // Keeping the battery from filling up, where the laptop can. Read when the control centre or the settings open.
    property bool canLimit: false
    property bool limit: false
    property int limitAt: 0             // percent; 0: the laptop does not say
    readonly property string limitName: limitAt ? "stop charging at " + limitAt + "%" : "stop charging early"
    readonly property bool hasCard: Machine.slot !== ""
    readonly property bool cardOn: !["", "D3cold"].includes(slot.text().trim()) // the NVIDIA card has power
    readonly property int left: (unplugged ? UPower.displayDevice.timeToEmpty : UPower.displayDevice.timeToFull) || 0 // seconds, 0: not known
    readonly property real watts: Math.abs(UPower.displayDevice.changeRate) || 0
    property bool awake: false          // no sleep while idle; the bar holds the inhibitor

    function setProfile(name) {
        const profile = [PowerProfile.PowerSaver, PowerProfile.Balanced, PowerProfile.Performance].find(p => names[p] === name);
        if (profile !== undefined) PowerProfiles.profile = profile;
    }
    function setLimit(on) {
        if (!battery) return;
        setter.command = ["busctl", "--system", "call", ...upower, "EnableChargeThreshold", "b", String(on)];
        setter.running = true;
    }
    function setAwake(on) { awake = on; }
    function leave(how) { if (["suspend", "reboot", "poweroff"].includes(how)) Quickshell.execDetached(["systemctl", how]); }
    function readCard() { slot.reload(); } // the kernel does not announce it; Stats calls this while it is on screen

    // The mouse pointer holds still too, see look.py
    onLivelyChanged: pointer.restart()
    Timer { id: pointer; interval: 1500; onTriggered: Quickshell.execDetached(["cave", "look"]) }

    // One message at 20 % and one at 8 %.
    readonly property int alarm: status !== "discharging" || !percent || percent > 20 ? 0 : percent > 8 ? 1 : 2
    onAlarmChanged: if (alarm) Quickshell.execDetached(["notify-send", "--app-name=battery", "--urgency=" + (alarm > 1 ? "critical" : "normal"),
        "Battery at " + percent + "%", alarm > 1 ? "Plug in the charger now." : "Plug in the charger soon."])

    readonly property var names: ({
        [PowerProfile.PowerSaver]: "power saver",
        [PowerProfile.Balanced]: "balanced",
        [PowerProfile.Performance]: "performance"
    })
    readonly property var battery: UPower.devices.values.find(d => d.isLaptopBattery) ?? null
    readonly property var upower: ["org.freedesktop.UPower", "/org/freedesktop/UPower/devices/battery_" + battery?.nativePath,
        "org.freedesktop.UPower.Device"]

    // Quickshell does not know the limit, so ask UPower itself.
    readonly property bool asked: battery !== null && (Panels.control || Panels.settings || Panels.pop === "battery")
    onAskedChanged: if (asked) getter.running = true
    Process {
        id: getter
        command: ["busctl", "--system", "get-property", ...root.upower, "ChargeThresholdEnabled", "ChargeThresholdSupported", "ChargeEndThreshold"]
        stdout: StdioCollector { 
            onStreamFinished: {
                const [on, can, at] = text.trim().split("\n").map(line => line.split(" ")[1]);
                root.limit = on === "true";
                root.canLimit = can === "true";
                root.limitAt = Number(at ?? 0);
            }
        }
    }
    Process { id: setter; onExited: getter.running = true }

    // The slot of the card, not the card: reading this never wakes it.
    FileView {
        id: slot
        path: Machine.slot
        blockLoading: true
        printErrors: false
    }

    // The bar's inhibitor does not count behind the lock screen, so look at `awake` too.
    IdleMonitor {
        enabled: root.saver && Prefs.sleepAfter > 0 && !root.awake
        timeout: Math.max(1, Prefs.sleepAfter) * 60
        onIsIdleChanged: if (isIdle) root.leave("suspend")
    }
}
