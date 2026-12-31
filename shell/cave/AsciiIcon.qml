// An app's icon made of characters, cols x rows of them. Without the shaders it is the plain picture.
import QtQuick
import qs

Item {
    id: root

    property alias source: picture.source
    property int cols: 26
    property int rows: 13

    width: Theme.x(cols)
    height: Theme.y(rows)

    Image {
        id: picture
        anchors.fill: parent
        visible: !letters.visible
        sourceSize: Qt.size(width, height)
        fillMode: Image.PreserveAspectFit
    }
    // The picture with its empty edges, so that a cell of the icon is a cell of the shader.
    ShaderEffectSource { id: whole; sourceItem: picture; visible: false }
    Letters { id: alphabet }
    ShaderEffect {
        id: letters
        property var icon: whole
        property var letters: alphabet.board
        property size uGrid: Qt.size(root.cols, root.rows)
        property color uAccent: Theme.accent
        anchors.fill: parent
        visible: Scene.world !== "" && status !== ShaderEffect.Error
        fragmentShader: Scene.world ? "file://" + Scene.world + "/icon.frag.qsb" : ""
    }
}
