// The top bar, two rows on every screen: launcher, workspaces and title, clock, background apps, what is on and
// how full it is; below them, on a line, the open windows and the music.
import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Wayland
import Quickshell.Widgets
import qs.services

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: bar

        required property var modelData
        readonly property int cols: Math.ceil(width / Theme.cellW)
        readonly property int clockCol: Math.floor(cols / 2) - 11
        readonly property var otherScreens: [...Quickshell.screens].map(s => s.name).filter(n => n !== modelData.name)
        readonly property var windows: modelData === Theme.laptop ? Niri.windows : []

        screen: modelData
        anchors { top: true; left: true; right: true }
        implicitHeight: Theme.y(2)
        color: Theme.ground
        WlrLayershell.namespace: "cave-bar"

        // An icon, a text, or both, that can be pressed and perhaps turned with the wheel.
        component Chip: Press {
            id: chip

            property string pic
            property string image // an app's own icon, for one without a pic
            property int level: 9
            property color ink: Theme.text
            property color fill: ink
            property string text
            property int textCols: 99
            property int pad: 0 // blanks on both sides, for a chip that stands on the line
            property string pop // its small panel, see Drop.qml
            property bool wheel: false
            signal turned(int steps)

            width: content.width + Theme.x(2 * pad)
            color: hot ? Theme.text : pop && Panels.pop === pop && Panels.popScreen === bar.modelData ? Theme.raised : Theme.ground
            onPressed: if (pop) Panels.drop(pop, bar.modelData, mapToItem(null, width / 2, 0).x)

            Row {
                id: content
                x: Theme.x(chip.pad)
                spacing: Theme.cellW
                Icon { name: chip.pic; visible: chip.pic; level: chip.level; ink: chip.shade(chip.ink); fill: chip.shade(chip.fill) }
                IconImage { visible: chip.image; source: chip.image; implicitWidth: Theme.x(2); implicitHeight: Theme.cellH }
                T {
                    visible: chip.text && chip.textCols > 0
                    width: Math.min(Math.ceil(implicitWidth / Theme.cellW), chip.textCols) * Theme.cellW
                    elide: Text.ElideRight
                    text: chip.text
                    color: chip.shade(chip.ink)
                }
            }
            WheelHandler {
                property real rest: 0 // a touchpad turns the wheel in many small parts of a step
                enabled: chip.wheel
                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                onWheel: e => {
                    rest += e.angleDelta.y / 120;
                    const steps = Math.trunc(rest);
                    rest -= steps;
                    if (steps) chip.turned(steps);
                }
            }
        }

        function percent(value) { return Prefs.numbers ? value + "%" : ""; }
        function turn(value, steps, min) { return Math.max(min, Math.min(100, value + steps * 5)); }

        SystemClock { id: clock; precision: SystemClock.Minutes }
        IdleInhibitor { window: bar; enabled: Power.awake }

        // ---- first row ----
        Row {
            id: left
            x: Theme.x(2)
            spacing: Theme.x(3)

            Chip { pic: "fire"; ink: Theme.accent; onPressed: Panels.toggle("launcher") }
            Row {
                spacing: Theme.cellW
                Repeater {
                    model: Niri.workspaces.filter(w => !bar.otherScreens.includes(w.output))
                    Chip {
                        required property var modelData
                        pic: modelData.active ? "on" : modelData.occupied ? "used" : "free"
                        ink: modelData.active ? Theme.text : modelData.occupied ? Theme.dim : Theme.faint
                        onPressed: Niri.action(["focus-workspace", String(modelData.idx)])
                    }
                }
            }
            T {
                id: title
                width: Math.max(0, Math.min(Math.ceil(implicitWidth / Theme.cellW) * Theme.cellW, Theme.x(bar.clockCol - 5) - x))
                elide: Text.ElideRight
                text: Niri.title || "desktop"
                color: Theme.dim
            }
        }

        T { x: Theme.x(bar.clockCol); text: Qt.formatDateTime(clock.date, "ddd d MMM"); color: Theme.dim }
        T { x: Theme.x(bar.clockCol + 12); text: Words.clock(clock.date); color: Theme.bright }

        Row {
            x: Theme.x(bar.cols - 2) - width
            spacing: Theme.x(2)

            Chip { visible: text; text: Niri.layout; ink: Theme.dim; onPressed: Niri.action(["switch-layout", "next"]) }
            Chip {
                readonly property bool news: Notifs.unread > 0 && !Notifs.dnd
                pic: Notifs.dnd ? "moon" : "bell"
                text: !news ? "" : Notifs.unread > 99 ? "99+" : Notifs.unread
                ink: news ? Theme.accent : Theme.dim
                pop: "messages"
            }
            Repeater { // the tray: apps that run in the background
                model: SystemTray.items
                Chip {
                    id: item
                    required property var modelData
                    readonly property bool quickShare: modelData.title === "open-quickshare" && Machine.has("open-quickshare")
                    function showMenu() { menu.show(modelData.menu, mapToItem(null, 0, 0).x); }
                    pic: quickShare ? "share" : ""
                    image: pic ? "" : modelData.icon
                    onPressed: quickShare ? Quickshell.execDetached(["open-quickshare", "--toggle"]) : modelData.onlyMenu ? showMenu() : modelData.activate()
                    TapHandler {
                        enabled: item.modelData.hasMenu
                        acceptedButtons: Qt.RightButton
                        onTapped: item.showMenu()
                    }
                }
            }
            Chip {
                visible: Machine.has("tailscale")
                pic: "tailnet"
                ink: Net.tailnet ? Theme.teal : Theme.faint
                pop: "tailnet"
            }
            Chip { pic: "wifi"; level: Net.wifiLevel; ink: Net.wifiOn ? Theme.text : Theme.faint; pop: "wifi" }
            Chip { pic: "bluetooth"; ink: Blue.on ? Theme.teal : Theme.faint; pop: "bluetooth" }
            Chip {
                visible: Light.can
                pic: "sun"
                text: bar.percent(Light.percent)
                wheel: true
                onTurned: steps => Light.set(bar.turn(Light.percent, steps, 1))
                pop: "screen"
            }
            Chip {
                readonly property var icon: Icons.volume(Sound.volume, Sound.muted)
                pic: icon.name
                level: icon.level
                text: bar.percent(Sound.volume)
                ink: Sound.muted ? Theme.dim : Theme.text
                wheel: true
                onTurned: steps => Sound.setVolume(bar.turn(Sound.volume, steps, 0))
                pop: "sound"
            }
            Chip {
                visible: Power.percent > 0 // 0: there is no battery
                pic: "battery"
                level: Icons.batteryLevel(Power.percent)
                fill: Words.batteryInk
                text: bar.percent(Power.percent)
                pop: "battery"
            }
            Chip { pic: "gear"; onPressed: Panels.toggle("settings") }
        }

        // ---- second row ----
        T { y: Theme.cellH; text: "-".repeat(bar.cols); color: Theme.faint }

        Row {
            id: windowRow
            // With many windows the names get shorter, and at last only the icons are left.
            readonly property int nameCols: Math.max(0, Math.min(20, Math.floor((bar.cols - 4 - music.width / Theme.cellW) / bar.windows.length) - 7))
            readonly property var pics: ({ nvim: "pencil", kitty: "terminal", obsidian: "gem", firefox: "globe", settings: "gear" })
            // An id such as org.gnome.Nautilus says less than the name in the app's desktop entry.
            function nameOf(appId) {
                const entry = appId?.includes(".") ? DesktopEntries.heuristicLookup(appId) : null;
                return (entry?.name || appId || "window").toLowerCase();
            }
            x: Theme.x(2)
            y: Theme.cellH
            spacing: Theme.x(2)
            Repeater {
                model: bar.windows
                Chip {
                    required property var modelData
                    pic: windowRow.pics[modelData.appId] ?? "apps"
                    text: windowRow.nameOf(modelData.appId)
                    textCols: windowRow.nameCols
                    pad: 1
                    ink: modelData.focused ? Theme.accent : Theme.dim
                    onPressed: Niri.action(["focus-window", "--id", String(modelData.id)])
                }
            }
        }

        Music {
            id: music
            x: Theme.x(bar.cols - 1) - width
            y: Theme.cellH
            wanted: bar.modelData === Theme.laptop && bar.windows.length * 6 < bar.cols - 32 // beside the bare icons
        }

        TrayMenu { id: menu; anchor.window: bar }
    }
}
