import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.services

Pop {
    id: root

    property var computers: [] // { name, here }: the others in the tailnet, those that are online first

    title: "tailnet"
    page: "network"

    Process {
        id: ask
        command: ["tailscale", "status", "--json"]
        running: Net.tailnet
        stdout: StdioCollector {
            onStreamFinished: {
                if (!text) return;
                root.computers = Object.values(JSON.parse(text).Peer ?? {})
                    .map(p => ({ name: p.DNSName.split(".")[0] || p.HostName, here: p.Online }))
                    .sort((a, b) => b.here - a.here || a.name.localeCompare(b.name));
            }
        }
    }
    Timer { interval: 5000; repeat: true; running: Net.tailnet; onTriggered: ask.running = true }

    Flip { cols: root.cols; name: "tailnet"; pic: "tailnet"; on: Net.tailnet; note: on ? "connected" : "off"; onFlipped: v => Net.setTailnet(v) }
    Gap {}
    Say { visible: !Net.tailnet; text: "Switch it on to reach your other computers." }
    Scroll {
        visible: Net.tailnet && root.computers.length
        width: Theme.x(root.cols)
        height: Theme.y(Math.min(10, allRows))
        Repeater {
            model: root.computers
            Choice {
                required property var modelData
                enabled: false
                mark: modelData.here ? " o" : " ."
                name: modelData.name
                on: modelData.here
                note: modelData.here ? "online" : "away"
            }
        }
    }
    Gap { visible: pixelscale.visible }
    Button { id: pixelscale; visible: Machine.has("pixelscale"); text: "open pixelscale"; ink: Theme.accent; onPressed: { Panels.pop = ""; Quickshell.execDetached(["pixelscale", "toggle"]); } }
}
