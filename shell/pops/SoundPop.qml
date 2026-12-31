import QtQuick
import Quickshell
import qs
import qs.services

Pop {
    id: root

    title: "sound"
    page: "sound"

    VolumeSlide { nameCols: 14; barCols: 20 }
    Flip { cols: root.cols; name: "sound off"; on: Sound.muted; onFlipped: v => Sound.setMuted(v) }
    Gap {}
    Level { name: "microphone"; value: Sound.micVolume; onMoved: v => Sound.setMicVolume(v) }
    Flip { cols: root.cols; name: "microphone off"; on: Sound.micMuted; onFlipped: v => Sound.setMicMuted(v) }

    Gap { visible: Sound.sinks.length }
    T { visible: Sound.sinks.length; text: "play on"; color: Theme.dim }
    Repeater {
        model: Sound.sinks
        Choice {
            required property var modelData
            mark: on ? "(*)" : "( )"
            name: modelData.name
            on: modelData.active
            onPressed: Sound.pickSink(modelData.id)
        }
    }

    Gap { visible: Sound.streams.length }
    T { visible: Sound.streams.length; text: "playing now"; color: Theme.dim }
    Repeater {
        // by id, so that a change of volume leaves the slider that is being moved
        model: ScriptModel { values: Sound.streams.slice(0, 6).map(s => s.id) }
        Level {
            required property var modelData
            readonly property var stream: Sound.streams.find(s => s.id === modelData) ?? ({ name: "", volume: 0 })
            name: stream.name.slice(0, 12)
            value: stream.volume
            onMoved: v => Sound.setStreamVolume(modelData, v)
        }
    }
}
