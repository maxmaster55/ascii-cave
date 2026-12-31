// What stands in the cave, and when the cave moves. One for the desktop's and the lock screen's cave.
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs
import qs.services

Singleton {
    id: root

    // the shaders and pictures made by world/build; empty: no cave, every Lit draws itself
    readonly property string world: Quickshell.env("CAVE_WORLD") ?? ""
    property var windows: []                 // those in which a cave is drawn now
    readonly property bool live: windows.length > 0

    readonly property bool sleeping: Panels.locked
    // On battery it also rests behind windows, and when the battery is low.
    readonly property bool still: Power.saver || !Prefs.moving || (sleeping && idle.isIdle)
        || (Power.unplugged && (Power.percent < 15 || (!sleeping && (Niri.covered || Niri.overview))))
    readonly property real fuel: Power.percent > 0 ? Math.max(.02, Power.percent / 100) : 1 // 0: no battery
    readonly property int flies: Math.min(4, Notifs.unread)

    property var items: []                   // every Lit; its host tells which cave it stands in
    signal redress()                         // a cave has to look at the items again
    function add(item) { items = [...items, item]; changed(); }
    function remove(item) { items = items.filter(i => i !== item); changed(); }
    function changed() { Qt.callLater(redress); }   // a Lit has new text, colour, kind or place

    function setDrawn(window, on) {
        windows = windows.filter(w => w !== window).concat(on ? [window] : []);
    }

    IdleMonitor { id: idle; enabled: root.sleeping; timeout: 120; respectInhibitors: false }

    // The numbers world.glsl knows the kinds by.
    readonly property var kinds: ({ blank: 7, frame: 8, glow: 9, solid: 10, wave: 11, stars: 12 })

    // The canvas picture that dress() fills, one for all caves and never freed: once Qt frees one, every new object in
    // the whole shell takes 0.1 ms from then on, and the shell hangs for seconds.
    property var image

    // Writes the items as cells of 192 x 54 for world.glsl: three blocks one under the other, [kind, letter, age],
    // [ink] and [three numbers that depend on the kind]. `seen` keeps every cell's letter and since when it is there,
    // and `now` is the time that new letters get.
    function dress(data, items, seen, now) {
        // Alpha is always full: Qt multiplies the colours by it.
        for (let k = 0; k < data.length; k++) data[k] = k % 4 === 3 ? 255 : 0;
        // Frames first: they are ground for the rest, whatever order the parts were made in.
        for (const item of items) if (item.kind === "frame") stamp(data, item);
        for (const item of items) if (item.kind !== "frame") stamp(data, item);
        for (let at = 0; at < cells; at++) {
            const letter = data[at * 4] * 256 + data[at * 4 + 1];
            if (letter !== seen.letters[at]) { seen.letters[at] = letter; seen.born[at] = now; }
            const age = now - seen.born[at];
            data[at * 4 + 2] = age < 0 || age > 2.55 ? 255 : Math.round(age * 100);
        }
    }
    readonly property int cells: 192 * 54

    // One item. No objects, strings or closures are made for a cell: there are thousands of them.
    function stamp(data, item) {
        const kind = item.kind, frame = kind === "frame", solid = kind === "solid", rows = item.text.split("\n"), h = rows.length;
        const x0 = Math.round(item.place.x / Theme.cellW), y0 = Math.round(item.place.y / Theme.cellH);
        const red = Math.round(item.color.r * 255), green = Math.round(item.color.g * 255), blue = Math.round(item.color.b * 255);
        const ofLetter = kinds[kind], ofBlank = frame ? kinds.blank : ofLetter;
        for (let j = 0; j < h; j++) {
            const row = rows[j], above = rows[j - 1] ?? "", below = rows[j + 1] ?? "", w = row.length;
            for (let i = 0; i < w; i++) {
                const x = x0 + i, y = y0 + j, code = row.charCodeAt(i), blank = code === 32;
                if (x < 0 || y < 0 || x >= 192 || y >= 54 || (blank && !frame && kind !== "wave")) continue;
                const k = (y * 192 + x) * 4, k1 = k + cells * 4, k2 = k1 + cells * 4;
                data[k] = blank ? ofBlank : ofLetter;
                data[k + 1] = blank ? 0 : code < 127 ? code : 63;
                data[k1] = red; data[k1 + 1] = green; data[k1 + 2] = blue;
                if (frame) { // the side it faces, and the share of the way down
                    data[k2] = i === w - 1 ? 2 : i === 0 ? 0 : 1;
                    data[k2 + 1] = j === h - 1 ? 2 : j === 0 ? 0 : 1;
                    data[k2 + 2] = Math.round(j / h * 255);
                } else if (solid) { // charCodeAt past the end is NaN, which is not above 32
                    data[k2] = 1 + (row.charCodeAt(i - 1) > 32 ? 1 : 0) - (row.charCodeAt(i + 1) > 32 ? 1 : 0);
                    data[k2 + 1] = 1 + (above.charCodeAt(i) > 32 ? 1 : 0) - (below.charCodeAt(i) > 32 ? 1 : 0);
                } else {
                    data[k2] = i; data[k2 + 1] = h - 1 - j; data[k2 + 2] = h;
                }
            }
        }
    }
}
