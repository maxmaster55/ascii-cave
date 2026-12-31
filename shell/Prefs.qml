// What the user chose, kept in ~/.local/state/cave/state.json. Setting a property saves it.
// Not called State: QtQuick has a type of that name, which would win.
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    property alias accent: saved.accent         // a name from look.json (ember, green, ice, pink) or any "#rrggbb"
    property alias light: saved.light           // light and shadow in the cave, 0 to 100
    property alias moving: saved.moving
    property alias wallpaper: saved.wallpaper   // cave or plain
    property alias numbers: saved.numbers       // numbers next to the bar's icons
    property alias clock24: saved.clock24       // 21:05 and not 09:05 PM
    property alias dnd: saved.dnd
    property alias toastPlace: saved.toastPlace // top right, top left or bottom right
    property alias toastStay: saved.toastStay   // seconds
    property alias sleepAfter: saved.sleepAfter // minutes in power saver, 0 = never
    property alias night: saved.night           // warmer colours at night
    property alias warmth: saved.warmth         // how warm, 0 to 100
    property alias city: saved.city             // where the weather is for; Weather.look() finds its place
    property alias lat: saved.lat
    property alias lon: saved.lon
    property alias used: saved.used             // { desktop entry id: how often it was started }; assign a new object

    FileView {
        path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/cave/state.json"
        blockLoading: true
        printErrors: false // there is no file before the first change
        watchChanges: true
        onFileChanged: reload()
        onAdapterUpdated: writeAdapter()

        JsonAdapter {
            id: saved
            property string accent: "ember"
            property int light: 60
            property bool moving: true
            property string wallpaper: "cave"
            property bool numbers: true
            property bool clock24: false
            property bool dnd: false
            property string toastPlace: "top right"
            property int toastStay: 5
            property int sleepAfter: 10
            property bool night: false
            property int warmth: 50
            property string city: ""
            property real lat: 0
            property real lon: 0
            property var used: ({})
        }
    }
}
