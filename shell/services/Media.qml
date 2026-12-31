// What is playing, from the media players on D-Bus.
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Mpris

Singleton {
    id: root

    readonly property string player: (source?.identity ?? "").toLowerCase() // empty: nothing to show
    readonly property string title: source?.trackTitle ?? ""
    readonly property string artist: source?.trackArtist ?? ""
    readonly property bool playing: source?.isPlaying ?? false
    property int position: 0        // seconds; call refresh() once a second while it is on screen
    readonly property int length: source?.lengthSupported ? source.length : 0

    function toggle() { if (source?.canTogglePlaying) source.togglePlaying(); }
    function next() { if (source?.canGoNext) source.next(); }
    function previous() { if (source?.canGoPrevious) source.previous(); }
    function refresh() { position = source?.positionSupported ? source.position : 0; }

    // The player that plays, or else the last one that did, so that it can be started again.
    readonly property var active: Mpris.players.values.find(p => p.isPlaying) ?? null
    property var last: null
    readonly property var source: active ?? (Mpris.players.values.includes(last) && last.playbackState === MprisPlaybackState.Paused ? last : null)
    onActiveChanged: if (active) last = active
    onSourceChanged: refresh()

    Connections {
        target: root.source
        function onPositionChanged() { root.refresh(); } // a jump or a new track
    }
}
