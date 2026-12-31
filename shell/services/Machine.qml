// What this computer has, found once at the start by ../machine.sh: parts it lacks are not shown.
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    property var tools: []          // programs that some buttons need
    property string backlight: ""   // folder of the screen's brightness; empty: it cannot be changed
    property string sensor: ""      // file with the processor's temperature
    property string slot: ""        // file with the power state of the NVIDIA card's slot

    function has(tool) { return tools.includes(tool); }

    Process {
        running: true
        command: ["sh", Quickshell.shellPath("machine.sh")]
        stdout: StdioCollector {
            onStreamFinished: {
                const facts = text.trim().split("\n").map(line => line.split(" ")), last = name => facts.find(f => f[0] === name)?.[1] ?? "";
                tools = facts.filter(f => f[0] === "tool").map(f => f[1]);
                backlight = last("backlight");
                sensor = last("sensor");
                slot = last("slot");
            }
        }
    }
}
