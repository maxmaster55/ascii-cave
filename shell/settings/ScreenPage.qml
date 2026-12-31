import QtQuick
import qs
import qs.services

Page {
    name: "screen"

    Entry {
        words: "brightness"
        shown: Light.can
        Slide { name: "brightness"; nameCols: 40; nameInk: Theme.text; textCols: 10; min: 1; value: Light.percent; onMoved: v => Light.set(v) }
    }
    Entry {
        words: "warmer colours at night light"
        Flip { cols: 104; noteCol: 40; name: "warmer colours at night"; note: "easier on the eyes"; on: Prefs.night; onFlipped: v => Prefs.night = v }
    }
    Entry {
        words: "how warm night light"
        shown: Prefs.night
        Slide { name: "how warm"; nameCols: 40; nameInk: Theme.text; textCols: 10; value: Prefs.warmth; onMoved: v => Prefs.warmth = v }
    }
    Line { name: "size of everything"; note: "niri's output scale, in ~/.config/niri/config.kdl" }
}
