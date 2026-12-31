// Bluetooth and its devices.
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Bluetooth

Singleton {
    id: root

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool on: adapter?.enabled ?? false
    readonly property bool looking: adapter?.discovering ?? false // searching for new devices
    // { id, name, connected, paired, busy }, busy: connecting, leaving or pairing. Those that send no name are left out.
    readonly property var devices: Bluetooth.devices.values
        .filter(d => d.paired || d.deviceName)
        .map(d => ({ id: d.address, name: d.name, connected: d.connected, paired: d.paired,
            busy: d.pairing || d.state === BluetoothDeviceState.Connecting || d.state === BluetoothDeviceState.Disconnecting }))
        .sort((a, b) => b.connected - a.connected || b.paired - a.paired || a.name.localeCompare(b.name))

    property var joining: null // connect to it once it is paired

    function find(id) { return Bluetooth.devices.values.find(d => d.address === id); }
    function set(value) { if (adapter) adapter.enabled = value; }
    function look(value) { if (on) adapter.discovering = value; }
    function join(id) { // pairs first when it has to
        const device = find(id);
        if (!device || device.connected) return;
        if (device.paired) return device.connect();
        joining = device;
        device.pair();
    }
    function leave(id) { find(id)?.disconnect(); }
    function forget(id) { find(id)?.forget(); }

    Connections {
        target: root.joining
        function onPairedChanged() {
            const device = root.joining;
            if (!device.paired) return;
            root.joining = null;
            device.trusted = true; // lets it connect by itself next time
            device.connect();
        }
    }
}
