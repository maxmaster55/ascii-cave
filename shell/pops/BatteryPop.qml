import QtQuick
import qs
import qs.services

Pop {
    id: root

    title: "battery"
    page: "power"

    Meter { nameCols: 0; barCols: 33; textCols: 5; share: Power.percent / 100; text: Power.percent + "%"; ink: Words.batteryInk }
    Say { text: [Words.battery, Power.left && Words.span(Power.left) + (Power.unplugged ? " left" : " to go")].filter(Boolean).join(", ") }
    Say { visible: Power.watts >= .5; text: (Power.unplugged ? "using " : "taking ") + Power.watts.toFixed(1) + " watts" }
    Gap {}
    Pick { options: Object.keys(Words.profiles); down: true; value: Power.profile; onPicked: name => Power.setProfile(name) }
    Say { text: Words.profiles[Power.profile] ?? "" }
    Gap {}
    Flip { cols: root.cols; visible: Power.canLimit; name: Power.limitName; on: Power.limit; onFlipped: v => Power.setLimit(v) }
    Flip { cols: root.cols; name: "stay awake"; on: Power.awake; onFlipped: v => Power.setAwake(v) }
}
