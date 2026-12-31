// What is typed under "find a setting". Every Entry asks here if it should show.
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property string text
    readonly property string needle: text.trim().toLowerCase()
    readonly property bool on: needle !== ""
    function has(words) { return words.toLowerCase().includes(needle); }
}
