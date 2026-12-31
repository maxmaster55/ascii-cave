// Colours by role and the character grid. The values come from ../look.json, which world/ and look.py read too;
// saving that file recolours the running shell.
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property var look: JSON.parse(file.text())

    readonly property color ground: look.colours.ground
    readonly property color raised: look.colours.raised   // behind the row the pointer or keyboard is on
    readonly property color line: look.colours.line
    readonly property color faint: look.colours.faint
    readonly property color mute: look.colours.mute       // the hint in an empty text field
    readonly property color dim: look.colours.dim
    readonly property color text: look.colours.text
    readonly property color bright: look.colours.bright
    readonly property color warm: look.colours.warm
    readonly property color teal: look.colours.teal
    readonly property color warn: look.colours.warn
    readonly property color accent: look.accents[Prefs.accent] ?? (Prefs.accent.startsWith("#") ? Prefs.accent : look.accents.ember)

    // Every character stands in a cell of 10 x 20 pixels: a 1920 x 1080 screen is 192 x 54 of them.
    readonly property string family: look.font.family
    readonly property int px: look.font.px
    readonly property int cellW: look.font.cellW
    readonly property int cellH: look.font.cellH
    // Letter spacing that makes a character exactly one cell wide; 0 with today's font and hinting.
    readonly property real fix: cellW - metrics.advanceWidth / metrics.text.length

    // The screen with the cave and the desktop parts: the one named in CAVE_SCREEN, the laptop's own, or the first.
    readonly property var laptop: [...Quickshell.screens].find(s => s.name === Quickshell.env("CAVE_SCREEN")) ?? [...Quickshell.screens].find(s => s.name.startsWith("eDP")) ?? Quickshell.screens[0] ?? null

    function x(col) { return col * cellW; }
    function y(row) { return row * cellH; }

    FileView {
        id: file
        path: Quickshell.shellPath("../look.json")
        blockLoading: true
        watchChanges: true
        onFileChanged: reload()
    }
    TextMetrics {
        id: metrics
        text: "0".repeat(192)
        font { family: root.family; pixelSize: root.px; hintingPreference: Font.PreferFullHinting; kerning: false }
    }
}
