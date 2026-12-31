// The alphabet as a picture for the shaders, drawn once: 6 rows of 16 letters with a blank after each, because some
// letters reach a pixel into the next cell. ink() in world/tools.glsl reads it.
import QtQuick
import qs

Item {
    readonly property alias board: board

    T {
        id: sheet
        color: "white"
        text: Array.from({ length: 6 }, (_, r) => Array.from({ length: 16 }, (_, c) => {
            const code = 32 + r * 16 + c;
            return code < 127 ? String.fromCharCode(code) : " ";
        }).join(" ")).join("\n")
    }
    ShaderEffectSource {
        id: board
        sourceItem: sheet
        sourceRect: Qt.rect(0, 0, Theme.x(32), Theme.y(6))
        textureSize: Qt.size(Theme.x(32), Theme.y(6))
        live: false; smooth: false; hideSource: true; visible: false
    }
}
