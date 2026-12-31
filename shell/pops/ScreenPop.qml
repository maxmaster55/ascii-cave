import QtQuick
import qs
import qs.services

Pop {
    id: root

    title: "screen"
    page: "screen"

    Level { name: "brightness"; pic: "sun"; min: 1; value: Light.percent; onMoved: v => Light.set(v) }
    Gap {}
    Flip { cols: root.cols; name: "warmer at night"; pic: "moon"; on: Prefs.night; note: on ? "on" : "off"; onFlipped: v => Prefs.night = v }
    Level { visible: Prefs.night; name: "how warm"; pic: "fire"; value: Prefs.warmth; onMoved: v => Prefs.warmth = v }
}
