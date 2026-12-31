import QtQuick
import qs
import qs.services

Page {
    name: "power"

    Entry {
        words: "profile " + Object.keys(Words.profiles).join(" ")
        Pick { name: "profile"; options: Object.keys(Words.profiles); value: Power.profile; onPicked: name => Power.setProfile(name) }
        T { x: Theme.x(40); y: Theme.cellH; text: Words.profiles[Power.profile] ?? ""; color: Theme.dim }
    }
    Head { text: "battery" }
    Entry {
        words: "battery charge"
        shown: Power.percent > 0
        Meter {
            name: "charge"
            nameCols: 40
            nameInk: Theme.text
            share: Power.percent / 100
            text: [Power.percent + "%", Words.battery].filter(Boolean).join(", ")
            textInk: Theme.dim
            ink: Words.batteryInk
        }
    }
    Entry {
        words: "battery health"
        shown: Power.health > 0
        Meter { name: "health"; nameCols: 40; nameInk: Theme.text; share: Power.health / 100; text: Power.health + "% of when it was new"; textInk: Theme.dim; ink: Theme.teal }
    }
    Entry {
        words: "battery limit " + Power.limitName
        shown: Power.canLimit
        Flip { cols: 104; noteCol: 40; name: Power.limitName; note: "keeps the battery healthy when it is always plugged in"; on: Power.limit; onFlipped: v => Power.setLimit(v) }
    }
    Head { text: "NVIDIA card"; here: Power.hasCard }
    Line { name: "now"; words: "NVIDIA card now"; shown: Power.hasCard; note: Power.cardOn ? "on" : "off" }
    Head { text: "sleep" }
    Entry {
        words: "sleep in power saver, sleep after"
        Pick {
            name: "in power saver, sleep after"
            options: ["10 min", "30 min", "never"]
            value: Prefs.sleepAfter ? Prefs.sleepAfter + " min" : "never"
            onPicked: time => Prefs.sleepAfter = parseInt(time) || 0
        }
    }
    Entry {
        words: "sleep stay awake"
        Flip { cols: 104; noteCol: 40; name: "stay awake"; note: "closing the lid still puts it to sleep"; on: Power.awake; onFlipped: v => Power.setAwake(v) }
    }
}
