import QtQuick
import qs

Page {
    name: "messages"

    Entry {
        words: "do not disturb"
        Flip { cols: 104; noteCol: 40; name: "do not disturb"; note: "messages wait in the control centre"; on: Prefs.dnd; onFlipped: v => Prefs.dnd = v }
    }
    Entry {
        words: "show them place"
        Pick { name: "show them"; options: ["top right", "top left", "bottom right"]; value: Prefs.toastPlace; onPicked: place => Prefs.toastPlace = place }
    }
    Entry {
        words: "they stay for seconds"
        Slide { name: "they stay for"; nameCols: 40; nameInk: Theme.text; textCols: 10; min: 2; max: 15; step: 1; unit: " s"; value: Prefs.toastStay; onMoved: v => Prefs.toastStay = v }
    }
}
