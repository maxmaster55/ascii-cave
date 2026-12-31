import QtQuick
import qs
import qs.services

Page {
    name: "keyboard"

    Entry {
        words: "language layout " + Niri.layouts.join(" ")
        shown: Niri.layouts.length
        Pick {
            name: "language"
            options: Niri.layouts
            value: Niri.layouts[Niri.layoutIndex] ?? ""
            onPicked: name => Niri.action(["switch-layout", String(Niri.layouts.indexOf(name))])
        }
        T { x: Theme.x(40); y: Theme.cellH; text: "Super Space switches it too."; color: Theme.dim }
    }
    Head { text: "shortcuts" }
    Line {
        name: "all shortcuts"
        note: "to change one, edit niri/config.kdl"
        buttons: Button { text: "show all shortcuts"; ink: Theme.accent; onPressed: Niri.action(["show-hotkey-overlay"]) }
    }
}
