// Volume, outputs, microphone and playing apps, from PipeWire. Volumes are 0 to 100.
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    id: root

    property int volume: 0
    property bool muted: false
    property int micVolume: 0
    property bool micMuted: false
    readonly property var sinks: outputs.map(n => ({ id: n.id, name: n.description || n.name, active: n === sink })) // { id, name, active }
    readonly property var streams: playing.map(n => ({                                                               // apps: { id, name, volume }
        id: n.id, name: n.properties["application.name"] || n.description || n.name, volume: percent(n) }))

    function setVolume(percent) { write(sink, percent); }
    function setMuted(on) { if (sink?.ready) sink.audio.muted = on; }
    function setMicVolume(percent) { write(mic, percent); }
    function setMicMuted(on) { if (mic?.ready) mic.audio.muted = on; }
    function pickSink(id) { Pipewire.preferredDefaultAudioSink = outputs.find(n => n.id === id) ?? null; }
    function setStreamVolume(id, percent) { write(playing.find(n => n.id === id), percent); }

    function write(node, percent) { if (node?.ready) node.audio.volume = Math.max(0, Math.min(100, percent)) / 100; }
    function percent(node) { return Math.round(node.audio.volume * 100); }

    readonly property var nodes: Pipewire.nodes.values.filter(n => n.audio)
    readonly property var outputs: nodes.filter(n => n.isSink && !n.isStream)
    readonly property var playing: nodes.filter(n => n.isSink && n.isStream)
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var mic: Pipewire.defaultAudioSource

    // PipeWire sends volumes only for nodes that are tracked.
    PwObjectTracker { objects: [root.sink, root.mic, ...root.playing].filter(n => n) }

    // While the output changes there is none for a moment. Keep the last values then, or the volume would jump to 0.
    readonly property var sinkNow: sink?.ready ? [percent(sink), sink.audio.muted] : null
    readonly property var micNow: mic?.ready ? [percent(mic), mic.audio.muted] : null
    onSinkNowChanged: if (sinkNow) [volume, muted] = sinkNow
    onMicNowChanged: if (micNow) [micVolume, micMuted] = micNow
}
