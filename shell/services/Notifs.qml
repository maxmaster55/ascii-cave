// Notifications: this is the notification server.
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications
import qs

Singleton {
    id: root

    // Newest first, 50 at most: { id, app, at, text, critical, fresh, actions: [{ id, text }] }.
    // text is title and body as plain text, at is the time as in 09:02 PM, fresh: not seen yet.
    property var history: []
    property var toasts: []      // those still on screen
    readonly property int unread: history.filter(m => m.fresh).length
    readonly property bool dnd: Prefs.dnd

    function dismiss(id) {       // from the screen and the history
        toasts = toasts.filter(m => m.id !== id);
        history = history.filter(m => m.id !== id);
        live[id]?.dismiss();
    }
    function clear() {
        toasts = history = [];
        for (const n of Object.values(live)) n.dismiss();
    }
    function seen() { if (unread) history = history.map(m => Object.assign({}, m, { fresh: false })); } // the control centre shows them
    function act(id, action) {   // the button of an action was pressed
        live[id]?.actions.find(a => a.identifier === action)?.invoke();
        dismiss(id);
    }

    property var live: ({})      // the notifications apps still know about, by our id

    // Apps should send plain text, because the server does not offer markup, but some do not ask.
    function plain(text) {
        return text.replace(/<br\s*\/?>/gi, "\n").replace(/<\/?(b|i|u|a|img)(\s[^>]*)?>/gi, "")
            .replace(/&lt;/g, "<").replace(/&gt;/g, ">").replace(/&quot;/g, "\"").replace(/&(#39|apos);/g, "'").replace(/&amp;/g, "&");
    }
    function message(id, n) {
        return {
            id: id, app: (n.appName || "message").toLowerCase(), at: Words.clock(new Date()),
            text: plain([n.summary, n.body].filter(t => t).join("\n")), critical: n.urgency === NotificationUrgency.Critical, fresh: true,
            actions: n.actions.map(a => ({ id: a.identifier, text: a.text || "open" }))
        };
    }

    function take(n) {
        const show = (!dnd || n.urgency === NotificationUrgency.Critical) && !Panels.locked;
        if (n.transient && !show) return; // not kept, so the server closes it
        n.tracked = true;
        // The server counts from 1 again after a restart, and the history is older than that.
        const id = Quickshell.processId + "-" + n.id;
        live[id] = n;
        n.closed.connect(() => root.closed(id));
        // An app may change its notification, for example to show progress.
        for (const change of [n.summaryChanged, n.bodyChanged, n.actionsChanged]) change.connect(() => Qt.callLater(root.update, id));

        // After a reload the server hands over its old ones again: they are in the history already.
        if (n.lastGeneration) return update(id);
        const m = message(id, n);
        if (!n.transient) history = [m, ...history].slice(0, 50);
        if (show) {
            until[id] = m.critical ? Infinity : Date.now() + Prefs.toastStay * 1000;
            toasts = [m, ...toasts];
        }
    }
    function update(id) {
        const n = live[id];
        if (!n) return;
        const { text, actions } = message(id, n);
        const change = list => list.map(m => m.id === id ? Object.assign({}, m, { text, actions }) : m);
        history = change(history);
        toasts = change(toasts);
    }
    // The app took it back, or it was dismissed. The history keeps the text, but its buttons lead nowhere now.
    function closed(id) {
        delete live[id];
        delete until[id];
        toasts = toasts.filter(m => m.id !== id);
        history = history.map(m => m.id === id ? Object.assign({}, m, { actions: [] }) : m);
    }

    property var until: ({})     // when a toast leaves the screen, by id
    Timer {
        interval: 250
        repeat: true
        running: root.toasts.some(m => !m.critical)
        onTriggered: {
            const over = root.toasts.filter(m => root.until[m.id] <= Date.now());
            if (!over.length) return;
            root.toasts = root.toasts.filter(m => !over.includes(m));
            for (const m of over) if (root.live[m.id]?.transient) root.live[m.id].expire();
        }
    }

    NotificationServer {
        keepOnReload: true
        persistenceSupported: true
        actionsSupported: true
        onNotification: n => root.take(n)
    }

    FileView {
        id: saved
        path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/cave/messages.json"
        blockLoading: true
        printErrors: false
    }
    Component.onCompleted: {
        try { history = JSON.parse(saved.text()); } catch (e) {} // none yet
        history = history.map(m => Object.assign({}, m, { actions: [] }));
    }
    onHistoryChanged: saved.setText(JSON.stringify(history))
}
