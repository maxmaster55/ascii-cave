// The shaders of world/ in four steps: heights, shadows, letters, picture. One timer moves them, and stops when
// the cave stands still, so that a still cave costs nothing. Loaded by Cave.qml.
import QtQuick
import Quickshell
import qs
import qs.services

Item {
    id: cave

    required property bool sleeping
    required property bool running
    required property HoverHandler pointer
    signal failed()

    readonly property bool moving: running && !Scene.still
    readonly property var win: Window.window
    readonly property string variant: sleeping ? "asleep" : "awake"
    property real t: 20             // the cave's clock, seconds
    property real since: 99         // seconds since the front was painted
    property real fuel: 0           // follows the battery slowly while the cave moves
    property vector3d torch         // the pointer is a small torch: place and strength
    property int frame: 0
    property int settle: 0          // ticks a still cave has left to finish its shadows
    property bool painted: false    // the front is new, the heights have to follow
    readonly property var seen: ({ letters: new Uint16Array(Scene.cells), born: new Float32Array(Scene.cells) }) // for Scene.dress

    width: Theme.x(192)
    height: Theme.y(54)
    Component.onCompleted: { fuel = Scene.fuel; stir(); }
    Component.onDestruction: { Scene.setDrawn(win, false); gate.open(true); }

    // Everything that changes a still picture ends here.
    function stir() { settle = 14; }
    onMovingChanged: stir()
    onRunningChanged: desk.requestPaint()
    Connections {
        target: Scene
        function onRedress() { desk.requestPaint(); }
        function onFuelChanged() { cave.stir(); }
        function onFliesChanged() { cave.stir(); }
    }
    Connections { target: Prefs; function onLightChanged() { cave.stir(); } }

    function tick(dt) {
        if (moving) {
            const p = pointer.point.position, x = p.x / 10, y = p.y / 10, near = torch.z < .02 ? 1 : .45;
            if (pointer.hovered) { torch.x += (x - torch.x) * near; torch.y += (y - torch.y) * near; }
            torch.z += ((pointer.hovered ? 1 : 0) - torch.z) * .2;
            fuel += (Scene.fuel - fuel) * .1;
            since += dt;
            t = t > 50000 ? 20 : t + dt; // the shaders' numbers get coarse after a day of moving
        } else {
            torch.z = 0;
            fuel = Scene.fuel;
            settle--;
        }
        if (painted) { heightBoard.scheduleUpdate(); painted = false; }
        shadowBoard.scheduleUpdate();
        frame++;
        if (frame === 12) Scene.setDrawn(win, true); // the first shadows are smooth now
    }

    component Pass: ShaderEffect {
        property string name
        property real uT: cave.t
        property real uSince: cave.moving ? cave.since : 99 // a still cave has no half-changed letters
        property real uFuel: cave.fuel
        property real uLight: Prefs.light / 100
        property real uSleep: cave.sleeping ? 1 : 0
        property real uMoving: cave.moving ? 1 : 0
        property real uEase: cave.frame < 6 ? 1 / (cave.frame + 1) : .22 // the first pictures average, then new ones fade in
        property int uFrame: cave.frame
        property int uFlies: Scene.flies
        property color uAccent: Theme.accent
        property vector4d uTorch: Qt.vector4d(cave.torch.x, cave.torch.y, 10, Math.max(.001, 13 * cave.torch.z))
        property var rock: rockPicture
        property var front: desk
        width: 192; height: 54
        blending: false
        fragmentShader: "file://" + Scene.world + "/" + name + ".frag.qsb"
        onStatusChanged: if (status === ShaderEffect.Error) { console.warn("cave:", name, log); cave.failed(); }
    }
    component Board: ShaderEffectSource {
        textureSize: Qt.size(192, 54)
        smooth: false; hideSource: true; visible: false
    }
    component Picture: Image {
        visible: false; smooth: false
        onStatusChanged: if (status === Image.Error) cave.failed()
    }

    Picture { id: rockPicture; source: "file://" + Scene.world + "/rock-" + cave.variant + ".ppm" }
    Picture { id: heightPicture; source: "file://" + Scene.world + "/heights-" + cave.variant + ".ppm" }
    Letters { id: alphabet }
    Canvas {
        id: desk
        width: 192; height: 162
        visible: false; smooth: false
        onPaint: {
            if (!cave.running) return;
            const g = getContext("2d");
            const image = Scene.image = Scene.image ?? g.createImageData(width, height);
            Scene.dress(image.data, Scene.items.filter(i => i.host === cave.win), cave.seen, cave.t);
            g.putImageData(image, 0, 0, 0, 0, width, height); // the form with three arguments writes nothing
            cave.since = cave.moving ? 0 : 99;
            cave.painted = true;
            cave.stir();
        }
    }

    Pass { id: heightPass; name: "heights"; property var heights: heightPicture }
    Board { id: heightBoard; sourceItem: heightPass; textureSize: Qt.size(384, 216); format: ShaderEffectSource.RGBA16F; smooth: true; live: false }
    Pass { id: shadowPass; name: "shadows"; property var ground: heightBoard; property var old: shadowBoard }
    Board { id: shadowBoard; sourceItem: shadowPass; format: ShaderEffectSource.RGBA16F; recursive: true; live: false }
    Pass { id: cellPass; name: "cells"; property var shadows: shadowBoard }
    Board { id: cellBoard; sourceItem: cellPass }
    ShaderEffect {
        property var cells: cellBoard
        property var letters: alphabet.board
        anchors.fill: parent
        blending: false
        fragmentShader: "file://" + Scene.world + "/show.frag.qsb"
        onStatusChanged: if (status === ShaderEffect.Error) { console.warn("cave: show", log); cave.failed(); }
    }

    Timer {
        id: clock
        // a Qt animation would draw 60 pictures a second; letters need far fewer
        interval: cave.frame < 12 ? 16 : 1000 / (Power.unplugged ? 8 : 15)
        repeat: true
        running: cave.running && (cave.moving || cave.settle > 0)
        onRunningChanged: if (!running) gate.open(true) // a still cave lets the desktop's parts redraw
        onTriggered: {
            gate.open(true);
            cave.tick(interval / 1000);
            cave.win.update(); // Qt forgets what was asked for while the gate was shut
        }
    }
    // One picture a tick: a changed pass makes Qt ask for a second one at once, and closing the window for updates as
    // soon as the first is prepared holds that back until the next tick.
    Item {
        id: gate
        readonly property var host: QsWindow.window
        function open(on) { if (host?.updatesEnabled !== undefined) host.updatesEnabled = on; } // a lock surface has none
        Connections {
            target: cave.win
            function onAfterAnimating() { if (clock.running) gate.open(false); }
        }
    }
}
