import QtQuick
import qs
import qs.services

Pop {
    id: root

    title: "messages"
    page: "messages"

    Flip { cols: root.cols; name: "do not disturb"; pic: "moon"; on: Prefs.dnd; note: on ? "on" : "off"; onFlipped: v => Prefs.dnd = v }
    Gap {}
    Say { visible: !Notifs.history.length; text: "No messages. Only the fire." }
    Messages { visible: Notifs.history.length; cols: root.cols; height: Theme.y(Math.min(18, allRows)) }
    Gap { visible: Notifs.history.length > 1 }
    Button { visible: Notifs.history.length > 1; text: "clear all"; ink: Theme.dim; onPressed: Notifs.clear() }
}
