// A picture of letters that lies over a whole screen for a moment. Keys and clicks go through it. Its owner makes it
// when it is needed and takes it away on over(), which always comes. Without its shader nothing shows.
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.cave

PanelWindow {
    id: root

    required property var modelData // the screen
    property string name            // of the shader in world/
    property real seconds
    property real share: 0          // how much of the time is over, 0 to 1
    signal over()

    screen: modelData
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    mask: Region {}
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "cave-" + name

    Letters { id: alphabet }
    ShaderEffect {
        property real uT: Math.min(1, root.share)
        property size uGrid: Qt.size(width / Theme.cellW, height / Theme.cellH)
        property color uGround: Theme.ground
        property color uFaint: Theme.faint
        property color uDim: Theme.dim
        property color uAccent: Theme.accent
        property color uBright: Theme.bright
        property var letters: alphabet.board
        anchors.fill: parent
        visible: Scene.world !== "" && status !== ShaderEffect.Error
        fragmentShader: Scene.world ? "file://" + Scene.world + "/" + root.name + ".frag.qsb" : ""
    }

    // A slow picture, such as the first one, holds it back and does not make it jump.
    FrameAnimation {
        running: true
        onTriggered: {
            root.share += Math.min(frameTime, .04) / root.seconds;
            if (root.share >= 1) root.over();
        }
    }
    Timer { running: true; interval: root.seconds * 1000 + 1000; onTriggered: root.over() }
}
