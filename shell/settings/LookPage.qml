import QtQuick
import Quickshell
import qs
import qs.services

Page {
    id: page
    name: "look"

    // The shell changes at once; niri, kitty, Firefox and the other apps a moment after the last change.
    function paint(colour) {
        Prefs.accent = colour;
        others.restart();
    }
    Timer { id: others; interval: 300; onTriggered: Quickshell.execDetached(["cave", "look", Prefs.accent]) }

    Entry {
        words: "colour accent " + Object.keys(Theme.look.accents).join(" ")
        Pick {
            name: "colour"
            options: Object.keys(Theme.look.accents)
            inks: Theme.look.accents
            value: Prefs.accent
            onPicked: name => page.paint(name)
        }
    }
    Entry {
        words: "colour accent any own hue rainbow"
        Slide {
            name: "any colour"
            nameCols: 40
            nameInk: Theme.text
            textCols: 10
            max: 359
            step: 6
            unit: ""
            value: Math.round(Math.max(0, Theme.accent.hslHue) * 360) % 360
            onMoved: hue => page.paint(String(Qt.hsla(hue / 360, 0.86, 0.66, 1)))
        }
    }
    Entry {
        words: "colour accent code hex"
        T { text: "colour code" }
        Field {
            x: Theme.x(parent.noteCol)
            cols: 12
            hint: String(Theme.accent)
            onAccepted: {
                const code = "#" + text.trim().replace(/^#/, "");
                if (/^#[0-9a-f]{6}$/i.test(code)) page.paint(code);
                text = "";
            }
        }
        T { x: Theme.x(parent.noteCol + 14); text: "for example #ff8800, then Enter"; color: Theme.dim }
    }
    Entry {
        words: "wallpaper background cave plain black"
        Pick {
            name: "wallpaper"
            options: ["cave", "plain black"]
            value: Prefs.wallpaper === "cave" ? "cave" : "plain black"
            onPicked: name => Prefs.wallpaper = name === "cave" ? "cave" : "plain"
        }
    }
    Head { text: "the cave" }
    Entry {
        words: "cave moving letters"
        Flip { cols: 104; noteCol: 40; name: "moving letters"; note: "off also saves power"; on: Prefs.moving; onFlipped: v => Prefs.moving = v }
    }
    Entry {
        words: "cave light and shadow"
        Slide { name: "light and shadow"; nameCols: 40; nameInk: Theme.text; textCols: 10; value: Prefs.light; onMoved: v => Prefs.light = v }
    }
    Head { text: "bar" }
    Entry {
        words: "bar numbers next to the icons"
        Flip { cols: 104; name: "numbers next to the icons"; on: Prefs.numbers; onFlipped: v => Prefs.numbers = v }
    }
    Head { text: "clock and weather" }
    Entry {
        words: "clock 24 hours time"
        Flip { cols: 104; noteCol: 40; name: "24-hour clock"; note: Words.clock(new Date()); on: Prefs.clock24; onFlipped: v => Prefs.clock24 = v }
    }
    Entry {
        words: "weather city place sunset"
        T { text: "city" }
        Field {
            x: Theme.x(parent.noteCol)
            cols: 24
            hint: Prefs.city || "for example Oslo"
            onAccepted: { if (text.trim()) Weather.look(text.trim()); text = ""; }
        }
        T { x: Theme.x(parent.noteCol + 26); text: Weather.problem || "for the weather and the time of sunset"; color: Theme.dim }
    }
}
