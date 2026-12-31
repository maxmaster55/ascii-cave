// The lock. This file holds everything the safety of the lock rests on, LockScreen.qml only its looks.
//
// The file $XDG_RUNTIME_DIR/cave-lock tells the `cave` command and the next start of the shell how things stand:
//   open     not locked
//   locking  asked for, the screen may still show the session
//   locked   niri confirmed that nothing of the session is visible
// If the shell dies while it is not `open`, niri keeps the screen locked and the restarted shell locks again. If that
// does not work either, cave-lock-rescue.service takes over with swaylock.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pam
import Quickshell.Wayland

Scope {
    id: root

    property string password: "" // until PAM asks for it, a moment after it was typed
    property string message: ""  // why the last try failed

    function lock() {
        if (session.locked) return;
        password = message = "";
        flag.setText("locking");
        session.locked = true;
    }
    function check(typed) {
        if (!typed || pam.active) return;
        password = typed;
        message = "";
        pam.start();
    }

    PamContext {
        id: pam
        config: "swaylock"
        onPamMessage: {
            if (!responseRequired) return;
            respond(root.password);
            root.password = "";
        }
        onCompleted: result => {
            root.password = "";
            if (result !== PamResult.Success) {
                root.message = result === PamResult.Failed ? "wrong password" : "could not check the password, try again";
                return;
            }
            // The only place that unlocks. In this order: if the shell dies in between, it locks again, while the other
            // way round nobody could open the screen any more.
            session.locked = false;
            flag.setText("open");
        }
    }

    WlSessionLock {
        id: session
        onSecureChanged: if (secure) flag.setText("locked")
        onLockedChanged: {
            Panels.locked = locked;
            Quickshell.watchFiles = !locked; // a file saved now must not restart the lock
        }

        WlSessionLockSurface {
            id: surface
            color: Theme.ground

            // Loaded by name, so that a mistake in it brings the plain field below and not a lock without one.
            Loader {
                id: looks
                active: surface.screen?.name === Theme.laptop?.name
                source: "LockScreen.qml"
                onLoaded: forceActiveFocus() // the plain field may have had the keys until now
            }
            Binding { target: looks.item; property: "message"; value: root.message }
            Binding { target: looks.item; property: "busy"; value: pam.active }
            Connections {
                target: looks.item
                function onSubmitted(password) { root.check(password); }
            }

            // Other monitors, which have the keyboard when the pointer is on them.
            Loader {
                active: looks.status !== Loader.Ready
                anchors.centerIn: parent
                onLoaded: forceActiveFocus()
                sourceComponent: FocusScope {
                    focus: true
                    implicitWidth: Theme.x(40)
                    implicitHeight: Theme.y(2)
                    T { text: "[ locked ] " + "*".repeat(field.length) }
                    T { y: Theme.y(1); text: pam.active ? "checking ..." : root.message; color: Theme.warn }
                    TextInput {
                        id: field
                        focus: true
                        opacity: 0
                        echoMode: TextInput.NoEcho
                        readOnly: pam.active
                        onAccepted: {
                            const typed = text;
                            clear();
                            root.check(typed);
                        }
                    }
                }
            }
        }
    }

    FileView {
        id: flag
        path: Quickshell.env("XDG_RUNTIME_DIR") + "/cave-lock"
        blockLoading: true
        blockWrites: true
        printErrors: false
    }
    IpcHandler {
        target: "lock"
        function lock(): void { root.lock(); }
    }

    // The last shell died while the screen was locked.
    Component.onCompleted: {
        if (!["locking", "locked"].includes(flag.text().trim())) return;
        session.locked = true;
        patience.start();
    }
    Timer {
        id: patience
        interval: 2000
        onTriggered: if (!session.secure) Quickshell.execDetached(["systemctl", "--user", "start", "cave-lock-rescue.service"])
    }
}
