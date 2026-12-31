import QtQuick
import qs
import qs.services

Page {
    name: "this computer"
    Component.onCompleted: Stats.readDisks()

    // --hold keeps the terminal open, so that the result can be read.
    function terminal(command) { Niri.action(["spawn", "--", "kitty", "--hold", ...command]); }

    Line { name: "system"; note: Stats.system }
    Line { name: "kernel"; note: Stats.kernel }
    Entry {
        words: "memory"
        Meter {
            name: "memory"
            nameCols: 40
            nameInk: Theme.text
            share: Stats.memUsed / Math.max(1, Stats.memTotal)
            text: Stats.memUsed.toFixed(1) + " of " + Stats.memTotal.toFixed(1) + " GB"
            textInk: Theme.dim
        }
    }
    Repeater {
        model: Stats.disks
        Entry {
            id: disk
            required property var modelData
            words: modelData.name
            Meter {
                name: disk.modelData.name
                nameCols: 40
                nameInk: Theme.text
                share: disk.modelData.used / Math.max(1, disk.modelData.total)
                text: Math.round(disk.modelData.used) + " of " + Math.round(disk.modelData.total) + " GB"
                textInk: Theme.dim
            }
        }
    }
    Head { text: "updates"; here: Machine.has("nixos-rebuild") }
    Line {
        name: "use changed settings files"
        words: "rebuild update use changed settings files"
        shown: Machine.has("nh")
        note: "asks for your password"
        buttons: Button { text: "rebuild in a terminal"; ink: Theme.accent; onPressed: terminal(["nh", "os", "switch"]) }
    }
    Line {
        id: older
        name: "the version before"
        words: "go back rollback the version before"
        shown: Machine.has("nixos-rebuild")
        note: "in case a rebuild broke something"
        buttons: Button {
            text: "go back"
            ink: Theme.accent
            onPressed: older.ask("Go back to the version before?", () => terminal(["sudo", "nixos-rebuild", "switch", "--rollback"]))
        }
    }
}
