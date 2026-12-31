// Wi-Fi from NetworkManager, and the tailnet.
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Networking

Singleton {
    id: root

    readonly property bool wifiOn: Networking.wifiEnabled
    readonly property int wifiLevel: joined ? level(joined) : 0 // 0 to 3, as the icon shows it
    readonly property string wifiName: joined?.name ?? ""       // the joined network, or empty
    // Strongest first: { name, level, known, secured, connected, busy }, busy: joining or leaving.
    // NetworkManager also lists saved networks that are out of reach.
    readonly property var networks: found.filter(n => n.connected || n.signalStrength > 0)
        .sort((a, b) => b.connected - a.connected || b.signalStrength - a.signalStrength)
        .map(n => ({ name: n.name, level: level(n), known: n.known, secured: secured(n), connected: n.connected, busy: n.stateChanging }))
    property string problem: ""     // why the last join failed, in plain words
    property bool scanning: false   // set it while a list of networks is on screen
    property bool tailnet: false

    readonly property var device: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var found: device?.networks.values ?? []
    readonly property var joined: found.find(n => n.connected) ?? null
    property var joining: null

    function level(net) { return net.signalStrength > 0.6 ? 3 : net.signalStrength > 0.35 ? 2 : 1; }
    function secured(net) { return net.security !== WifiSecurityType.Open && net.security !== WifiSecurityType.Owe; }
    function find(name) { return found.find(n => n.name === name); }

    function setWifi(on) { Networking.wifiEnabled = on; }
    function setTailnet(on) { Quickshell.execDetached(["tailscale", on ? "up" : "down"]); }
    function join(name, password = "") {
        const net = find(name);
        if (!net || net.connected) return;
        problem = "";
        joining = net;
        if (password) {
            const takes = [WifiSecurityType.WpaPsk, WifiSecurityType.Wpa2Psk, WifiSecurityType.Sae];
            if (takes.includes(net.security)) net.connectWithPsk(password);
            else problem = "this kind of network needs more than a password";
        } else if (net.known || !secured(net)) {
            net.connect();
        } else {
            problem = "needs a password";
        }
    }
    function leave(name) { find(name)?.disconnect(); }
    function forget(name) { find(name)?.forget(); }

    Connections {
        target: root.joining
        function onConnectionFailed(reason) {
            root.problem = reason === ConnectionFailReason.NoSecrets ? "wrong password"
                : reason === ConnectionFailReason.WifiNetworkLost ? "the network is out of reach"
                : reason === ConnectionFailReason.WifiAuthTimeout ? "the network did not answer" : "could not join";
        }
    }
    Binding {
        target: root.device
        property: "scannerEnabled"
        value: root.scanning
        when: root.device !== null
    }

    // Tailscale's address (fd7a:115c:a1e0:...) exists only while it is connected.
    FileView {
        id: addresses
        path: "/proc/net/if_inet6"
        onLoaded: root.tailnet = /^fd7a115ca1e0.*tailscale0$/m.test(text())
    }
    Watch {
        command: ["ip", "monitor", "address"]
        onLine: addresses.reload()
    }
}
