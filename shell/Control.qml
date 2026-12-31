// The control centre: switches, volume, power, music, messages and the way out.
import QtQuick
import Quickshell
import qs.services

Sheet {
    id: root

    name: "control"
    panel: frame

    Component.onCompleted: Notifs.seen()
    Connections { target: Notifs; function onHistoryChanged() { Notifs.seen(); } }

    Frame {
        id: frame
        readonly property int wide: 52 // characters inside
        x: root.width - width - Theme.x(2)
        y: Theme.y(3)
        cols: 58
        rows: 45
        ink: Theme.accent
        title: "[ control ]"
        rules: [{ row: 11, title: "[ power ]" }, { row: 21, title: "[ playing ]" }, { row: 28, title: "[ messages ]" }, { row: 41, title: "[ leave ]" }]

        Press {
            id: settings
            x: Theme.x(38)
            width: Theme.x(17)
            color: hot ? Theme.text : Theme.ground
            onPressed: Panels.showSettings(Panels.page)
            Icon { x: Theme.x(1); name: "gear"; ink: settings.shade(Theme.accent) }
            T { x: Theme.x(4); text: "all settings"; color: settings.shade(Theme.accent) }
        }

        Column {
            x: Theme.x(3)
            y: Theme.y(2)
            Flip {
                name: "wifi"
                pic: "wifi"
                on: Net.wifiOn
                busy: on && Net.networks.some(n => n.busy)
                note: !on ? "off" : busy ? "one moment" : Net.wifiName || "not connected"
                onFlipped: v => Net.setWifi(v)
            }
            Flip {
                name: "bluetooth"
                pic: "bluetooth"
                on: Blue.on
                busy: on && Blue.devices.some(d => d.busy)
                note: busy ? "one moment" : on ? Blue.devices.filter(d => d.connected).map(d => d.name).join(", ") || "no device" : "off"
                onFlipped: v => Blue.set(v)
            }
            Flip { visible: Machine.has("tailscale"); name: "tailnet"; pic: "tailnet"; on: Net.tailnet; note: on ? "connected" : "off"; onFlipped: v => Net.setTailnet(v) }
            Flip { name: "do not disturb"; pic: "moon"; on: Prefs.dnd; note: on ? "on" : "off"; onFlipped: v => Prefs.dnd = v }
            Flip { name: "stay awake"; pic: "cup"; on: Power.awake; note: on ? "on" : "off"; onFlipped: v => Power.setAwake(v) }
        }
        VolumeSlide { x: Theme.x(3); y: Theme.y(8) }
        Slide { x: Theme.x(3); y: Theme.y(9); visible: Light.can; name: "brightness"; pic: "sun"; min: 1; value: Light.percent; onMoved: v => Light.set(v) }

        Pick { x: Theme.x(3); y: Theme.y(13); options: Object.keys(Words.profiles); gap: 5; value: Power.profile; onPicked: name => Power.setProfile(name) }
        T { x: Theme.x(3); y: Theme.y(14); text: Words.profiles[Power.profile] ?? ""; color: Theme.dim }
        Meter { x: Theme.x(3); y: Theme.y(16); visible: Power.percent > 0; name: "battery"; pic: "bolt"; share: Power.percent / 100; text: Power.percent + "%"; textCols: 4; ink: Words.batteryInk }
        T { x: Theme.x(17); y: Theme.y(17); text: Words.battery; color: Theme.dim }
        Flip { x: Theme.x(3); y: Theme.y(19); cols: 24; visible: Power.canLimit; name: Power.limitName; on: Power.limit; onFlipped: v => Power.setLimit(v) }

        T { x: Theme.x(3); y: Theme.y(23); visible: !Media.player; text: "Nothing is playing."; color: Theme.dim }
        Item {
            id: music
            x: Theme.x(3)
            y: Theme.y(22)
            visible: Media.player
            readonly property string time: Words.time(Media.position) + (Media.length ? " of " + Words.time(Media.length) : "")
            // what is left of the row beside the three buttons and the time
            readonly property int bar: Media.length ? frame.wide - 22 - time.length - 1 : 0
            readonly property int done: Math.min(bar - 1, Math.floor(Media.position / Math.max(1, Media.length) * bar))

            T { y: Theme.y(1); width: Theme.x(30); elide: Text.ElideRight; text: Media.title || Media.player }
            T { y: Theme.y(2); width: Theme.x(30); elide: Text.ElideRight; text: Media.artist; color: Theme.dim }
            // Bars that only say that something plays: they do not follow the sound.
            T {
                id: wave
                readonly property int bars: 20
                property int beat: 0
                x: Theme.x(frame.wide - bars)
                color: Theme.accent
                text: {
                    const high = Array.from({ length: bars }, (_, i) => Media.playing ? 1.6 + 1.4 * Math.sin(i * 1.7 + beat * .9) * Math.cos(i * .6 - beat * .5) : .3);
                    return [2, 1, 0].map(row => high.map(h => " .:|"[Math.max(0, Math.min(3, Math.round((h - row) * 3)))]).join("")).join("\n");
                }
                Timer { interval: 200; repeat: true; running: Media.playing && Power.lively; onTriggered: wave.beat++ }
            }
            Row {
                y: Theme.y(4)
                spacing: Theme.cellW
                Button { text: "<<"; ink: Theme.dim; onPressed: Media.previous() }
                Button { text: Media.playing ? "||" : "|>"; ink: Theme.accent; onPressed: Media.toggle() }
                Button { text: ">>"; ink: Theme.dim; onPressed: Media.next() }
            }
            T { x: Theme.x(22); y: Theme.y(4); visible: music.bar; text: "=".repeat(Math.max(0, music.done)); color: Theme.accent }
            T { x: Theme.x(22 + music.done); y: Theme.y(4); visible: music.bar; text: "o" + "-".repeat(Math.max(0, music.bar - music.done - 1)); color: Theme.faint }
            T { x: Theme.x(frame.wide) - width; y: Theme.y(4); text: music.time; color: Theme.dim }
            Timer { interval: 1000; repeat: true; running: Media.playing; onTriggered: Media.refresh() }
        }

        Button {
            x: Theme.x(55) - width
            y: Theme.y(28)
            visible: Notifs.history.length > 1
            color: hot ? Theme.text : Theme.ground
            text: "clear all"
            ink: Theme.dim
            onPressed: Notifs.clear()
        }
        T { x: Theme.x(3); y: Theme.y(30); visible: !Notifs.history.length; text: "No messages. Only the fire."; color: Theme.dim }
        Scroll {
            x: Theme.x(3)
            y: Theme.y(30)
            width: Theme.x(frame.wide)
            height: Theme.y(10)
            spacing: Theme.cellH
            Repeater {
                // by id, so that a new message leaves the others and the keyboard where they are
                model: ScriptModel { values: Notifs.history.map(m => m.id) }
                Item {
                    id: note
                    required property var modelData
                    readonly property var message: Notifs.history.find(m => m.id === modelData) ?? { app: "", at: "", text: "", actions: [] }
                    width: Theme.x(frame.wide)
                    height: words.height
                    T { id: app; text: note.message.app.slice(0, 32); color: note.message.critical ? Theme.warn : Theme.accent }
                    T { x: app.width + Theme.x(2); text: note.message.at; color: Theme.dim }
                    Button { x: parent.width - width; text: "x"; ink: Theme.dim; onPressed: Notifs.dismiss(note.modelData) }
                    Column {
                        id: words
                        topPadding: Theme.cellH
                        T { width: Theme.x(frame.wide); wrapMode: Text.Wrap; maximumLineCount: 6; text: note.message.text }
                        Row {
                            spacing: Theme.cellW
                            Repeater {
                                model: note.message.actions
                                Button {
                                    required property var modelData
                                    text: modelData.text.slice(0, 40)
                                    ink: Theme.accent
                                    onPressed: Notifs.act(note.modelData, modelData.id)
                                }
                            }
                        }
                    }
                }
            }
        }

        // "yes" stands where no button was, so a double click cannot switch the laptop off.
        Ask { id: ask; x: Theme.x(3); y: Theme.y(43) }
        Item {
            x: Theme.x(3)
            y: Theme.y(43)
            visible: !ask.open
            Button { text: "lock"; ink: Theme.accent; onPressed: { root.close(); Niri.action(["spawn", "--", "cave", "lock"]); } }
            Button { x: Theme.x(12); text: "sleep"; onPressed: { root.close(); Power.leave("suspend"); } }
            Button { x: Theme.x(25); text: "restart"; onPressed: ask.ask("Restart now?", () => Power.leave("reboot")) }
            Button { x: Theme.x(39); text: "power off"; onPressed: ask.ask("Power off now?", () => Power.leave("poweroff")) }
        }
    }
}
