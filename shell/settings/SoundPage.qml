import QtQuick
import Quickshell
import qs
import qs.services

Page {
    name: "sound"

    Entry {
        words: "volume"
        VolumeSlide { pic: ""; nameCols: 40; nameInk: Theme.text; textCols: 10 }
    }
    Entry {
        words: "sound off mute"
        Flip { cols: 104; name: "sound off"; on: Sound.muted; onFlipped: v => Sound.setMuted(v) }
    }
    Entry {
        words: "play on output speakers headphones"
        shown: Sound.sinks.length
        Pick {
            name: "play on"
            down: true
            options: Sound.sinks.map(s => s.name)
            value: Sound.sinks.find(s => s.active)?.name ?? ""
            onPicked: name => Sound.pickSink(Sound.sinks.find(s => s.name === name).id)
        }
    }
    Line { shown: !Sound.sinks.length; name: "play on"; note: "no output found" }
    Head { text: "microphone" }
    Entry {
        words: "microphone"
        Slide { name: "microphone"; nameCols: 40; nameInk: Theme.text; textCols: 10; value: Sound.micVolume; onMoved: v => Sound.setMicVolume(v) }
    }
    Entry {
        words: "microphone off mute"
        Flip { cols: 104; name: "microphone off"; on: Sound.micMuted; onFlipped: v => Sound.setMicMuted(v) }
    }
    Head { text: "apps that are playing" }
    Line { shown: !Sound.streams.length && !Find.on; name: "Nothing is playing." }
    Repeater {
        model: ScriptModel { values: Sound.streams.map(s => s.id) }
        Entry {
            id: app
            required property var modelData
            readonly property var stream: Sound.streams.find(s => s.id === modelData) ?? ({ name: "", volume: 0 })
            words: stream.name
            Slide {
                name: app.stream.name.slice(0, 38)
                nameCols: 40
                nameInk: Theme.text
                textCols: 10
                value: app.stream.volume
                onMoved: v => Sound.setStreamVolume(app.modelData, v)
            }
        }
    }
}
