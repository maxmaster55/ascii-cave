// What the lock screen looks like, for the main screen. Lock.qml decides: it gets the password from submitted()
// and answers with busy and message.
import QtQuick
import Quickshell
import qs.cave
import qs.services

Stage {
    id: root

    property string message     // why the last try failed; hidden once a new one is typed
    property bool busy: false   // the password is being checked
    signal submitted(string password)

    // The only way out for the password; the field is empty before anybody hears of it.
    function submit() {
        const password = field.text;
        if (busy || !password) return;
        field.clear();
        submitted(password);
    }

    focus: true

    SystemClock { id: clock; precision: SystemClock.Minutes }

    // Text in the middle of an empty piece of the cave.
    component Plate: Item {
        id: plate
        property int cols
        property alias text: words.text
        property alias ink: words.color
        Lit { kind: "frame"; text: " ".repeat(plate.cols) }
        T { id: words; x: Math.floor((plate.cols - text.length) / 2) * Theme.cellW }
    }

    Cave { sleeping: true }

    Lit { x: Theme.x(64); y: Theme.y(14); kind: "solid"; text: Cells.big(Words.clock(clock.date).slice(0, 5), 2); color: Theme.bright }
    Plate { x: Theme.x(129); y: Theme.y(23); cols: 4; visible: !Prefs.clock24; text: Words.clock(clock.date).slice(6); ink: Theme.accent }
    Plate { x: Theme.x(83); y: Theme.y(26); cols: 26; text: Qt.formatDateTime(clock.date, "dddd d MMMM") }

    Frame {
        x: Theme.x(74); y: Theme.y(29)
        cols: 44; rows: 5
        lit: true
        ink: Theme.accent
        title: "[ locked ]"

        TextInput {
            id: field
            opacity: 0
            focus: true
            echoMode: TextInput.NoEcho
            inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText
            readOnly: root.busy
            onAccepted: root.submit()
        }
        T { x: Theme.x(3); y: Theme.y(2); text: "password"; color: Theme.dim }
        T {
            id: stars
            x: Theme.x(12); y: Theme.y(2)
            text: "*".repeat(Math.min(17, field.length))
        }
        T { x: stars.x + stars.width; y: Theme.y(2); visible: !root.busy; text: "_"; color: Theme.accent }
        Button {
            x: Theme.x(31); y: Theme.y(2)
            activeFocusOnTab: false // the keys always go to the password
            text: "unlock"
            ink: Theme.accent
            onPressed: root.submit()
        }
        T {
            x: Theme.x(3); y: Theme.y(3)
            width: Theme.x(38)
            elide: Text.ElideRight
            text: root.busy ? "checking ..." : field.length ? "" : root.message
            color: root.busy ? Theme.dim : Theme.warn
        }
    }

    Rectangle {
        x: root.width - width
        width: signs.width + Theme.x(4)
        height: Theme.cellH
        color: Theme.ground
        Row {
            id: signs
            x: Theme.x(2)
            spacing: Theme.x(2)
            T { visible: text; text: Niri.layout; color: Theme.dim }
            Icon { name: "wifi"; level: Net.wifiLevel; ink: Net.wifiOn ? Theme.text : Theme.faint }
            Row {
                visible: Power.percent > 0
                spacing: Theme.cellW
                Icon { name: "battery"; level: Icons.batteryLevel(Power.percent); fill: Words.batteryInk }
                T { text: Power.percent + "%" }
            }
        }
    }
}
