// Behind the windows: the cave with the clock, system, weather, music and calendar on the main screen,
// plain ground on every other screen.
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.cave
import qs.services

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: desktop

        required property var modelData

        screen: modelData
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        color: Theme.ground
        WlrLayershell.layer: WlrLayer.Background
        WlrLayershell.namespace: "cave-desktop"

        Loader {
            active: desktop.modelData === Theme.laptop
            sourceComponent: parts
        }
    }

    readonly property Component parts: Stage {
        SystemClock { id: clock; precision: SystemClock.Minutes }

        component Part: Frame { lit: true; ink: Theme.faint }

        Cave {}

        Part {
            x: Theme.x(4); y: Theme.y(3)
            cols: 44; rows: 11
            Lit { x: Theme.x(3); y: Theme.y(2); kind: "solid"; text: Cells.big(Words.clock(clock.date).slice(0, 5)); color: Theme.bright }
            T { x: Theme.x(39); y: Theme.y(6); text: Words.clock(clock.date).slice(6); color: Theme.accent }
            T { x: Theme.x(3); y: Theme.y(8); text: Qt.formatDateTime(clock.date, "dddd d MMMM") }
        }

        Part {
            x: Theme.x(4); y: Theme.y(15)
            cols: 44; rows: 8
            title: "[ system ]"

            component Reading: Meter { lit: true; nameCols: 6; barCols: 24; textCols: 6 }
            Column {
                x: Theme.x(3); y: Theme.y(2)
                Reading { name: "cpu"; share: Stats.cpu / 100; text: Stats.cpu + "%" }
                Reading { name: "temp"; share: Stats.temp / 115; text: Stats.temp + "C" }
                Reading { name: "mem"; share: Stats.memUsed / (Stats.memTotal || 1); text: Stats.memUsed.toFixed(1) + "G" }
                Reading { // only on or off: asking the card for more would wake it
                    visible: Power.hasCard
                    name: "gpu"
                    text: Power.cardOn ? "on" : "idle"
                    edge: Power.cardOn ? Theme.text : Theme.faint
                    textInk: Power.cardOn ? Theme.text : Theme.dim
                }
            }
        }

        Part {
            id: weather
            x: Theme.x(4); y: Theme.y(24)
            cols: 44; rows: 9
            title: "[ weather ]"

            readonly property string kind: Weather.kind === "clear" ? (Weather.night ? "moon" : "sun") : Weather.kind
            readonly property var pictures: ({
                moon: "   .--'\n  /  /\n |  |\n  \\  \\\n   `--.",
                sun: "  \\  |  /\n   .---.\n-- |   | --\n   `---'\n  /  |  \\",
                cloud: "\n    .--.\n .-(    )-.\n(__________)",
                fog: "\n - - - - - -\n- - - - - -\n - - - - - -\n- - - - - -",
                rain: "    .--.\n .-(    )-.\n(__________)\n  / / / /\n / / / /",
                snow: "    .--.\n .-(    )-.\n(__________)\n  *  *  *\n *  *  *",
                storm: "    .--.\n .-(    )-.\n(__________)\n   /_  /_\n   /   /"
            })
            readonly property var inks: ({ moon: Theme.warm, sun: Theme.warm, storm: Theme.warm, rain: Theme.teal, snow: Theme.text })

            Lit {
                x: Theme.x(2); y: Theme.y(1)
                visible: Weather.ready && weather.kind === "moon"
                kind: "stars"
                text: "  *        +\n*\n             *\n +\n            +\n  *\n          *"
                color: Theme.dim
            }
            Lit {
                x: Theme.x(5); y: Theme.y(2)
                visible: Weather.ready
                kind: "glow"
                text: weather.pictures[weather.kind] ?? weather.pictures.cloud
                color: weather.inks[weather.kind] ?? Theme.dim
            }
            Column {
                x: Theme.x(21); y: Theme.y(3)
                visible: Weather.ready
                T { width: Theme.x(21); elide: Text.ElideRight; text: Weather.text + ", " + Weather.temperature + "C" }
                T { text: "high " + Weather.high + "C, low " + Weather.low + "C"; color: Theme.dim }
                T { text: "wind " + Weather.wind + " km/h"; color: Theme.dim }
            }
            T { x: Theme.x(3); y: Theme.y(2); visible: !Weather.ready; text: Weather.place ? "not known yet" : "Name your city in the\nsettings, on page look."; color: Theme.dim }
        }

        Part {
            id: music
            x: Theme.x(4); y: Theme.y(45)
            cols: 44; rows: 7
            title: "[ playing ]"
            visible: Media.player !== ""

            readonly property int done: Media.length > 0 ? Math.min(22, Math.floor(Media.position / Media.length * 22)) : 0

            Lit {
                x: Theme.x(23); y: Theme.y(1)
                kind: Media.playing ? "wave" : "glow"
                text: Media.playing ? "  .      .     .  \n.:|: .:||:. .:|:. \n||||:|||||||:|||||" : "\n\n" + ".".repeat(18)
                color: Theme.accent
            }
            T { x: Theme.x(3); y: Theme.y(2); width: Theme.x(19); elide: Text.ElideRight; text: Media.title || Media.player }
            T { x: Theme.x(3); y: Theme.y(3); width: Theme.x(19); elide: Text.ElideRight; text: Media.artist; color: Theme.dim }
            Button { x: Theme.x(3); y: Theme.y(4); text: Media.playing ? "||" : "|>"; ink: Theme.accent; onPressed: Media.toggle() }
            Lit { x: Theme.x(10); y: Theme.y(4); kind: "glow"; text: "=".repeat(music.done); color: Theme.accent }
            T { x: Theme.x(10 + music.done); y: Theme.y(4); text: "o" + "-".repeat(22 - music.done); color: Theme.faint }
            T { x: Theme.x(34); y: Theme.y(4); text: Words.time(Media.position) }

            Timer {
                running: music.visible && Media.playing && !Niri.covered && !Panels.locked
                interval: 1000
                repeat: true
                triggeredOnStart: true
                onTriggered: Media.refresh()
            }
        }

        Part {
            id: calendar
            x: Theme.x(156); y: Theme.y(3)
            cols: 32; rows: 11
            title: "[ " + Qt.formatDateTime(clock.date, "MMMM yyyy").toLowerCase() + " ]"

            readonly property int today: clock.date.getDate()
            readonly property int before: new Date(clock.date.getFullYear(), clock.date.getMonth(), 1).getDay() // empty places in the first week
            readonly property int days: new Date(clock.date.getFullYear(), clock.date.getMonth() + 1, 0).getDate()
            readonly property int place: before + today - 1

            T { x: Theme.x(2); y: Theme.y(2); text: " su  mo  tu  we  th  fr  sa"; color: Theme.dim }
            T {
                x: Theme.x(2); y: Theme.y(3)
                text: ("    ".repeat(calendar.before) + Array.from({ length: calendar.days }, (_, i) => String(i + 1).padStart(3) + " ").join("")).match(/.{1,28}/g).join("\n")
            }
            Rectangle {
                x: Theme.x(2 + calendar.place % 7 * 4); y: Theme.y(3 + Math.floor(calendar.place / 7))
                width: Theme.x(4); height: Theme.cellH
                color: Theme.accent
                T { text: "[" + String(calendar.today).padStart(2) + "]"; color: Theme.ground }
            }
        }
    }
}
