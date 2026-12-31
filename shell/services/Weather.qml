// The weather at Prefs.lat and Prefs.lon, from open-meteo. The request holds nothing but that place, rounded to about
// a kilometre.
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs

Singleton {
    id: root

    readonly property bool ready: now !== null
    readonly property string kind: describe(now?.code)[0] // clear, cloud, fog, rain, snow or storm: which picture to draw
    readonly property bool night: now?.night ?? false
    readonly property string text: describe(now?.code)[1]
    readonly property int temperature: now?.temperature ?? 0 // C
    readonly property int high: now?.high ?? 0
    readonly property int low: now?.low ?? 0
    readonly property int wind: now?.wind ?? 0               // km/h

    property var now: null // the last answer, with its time and place, as kept in the cache

    function describe(code) { // WMO weather codes
        if (code >= 95) return ["storm", "Storm"];
        if (code >= 85) return ["snow", "Snow showers"];
        if (code >= 80) return ["rain", "Showers"];
        if (code >= 71) return ["snow", "Snow"];
        if (code >= 61) return ["rain", "Rain"];
        if (code >= 51) return ["rain", "Drizzle"];
        if (code >= 45) return ["fog", "Fog"];
        if (code === 3) return ["cloud", "Overcast"];
        if (code >= 1) return ["cloud", code === 1 ? "Mostly clear" : "Partly cloudy"];
        return ["clear", "Clear"];
    }

    readonly property string cache: Quickshell.env("XDG_CACHE_HOME") || Quickshell.env("HOME") + "/.cache"
    readonly property string place: Prefs.lat || Prefs.lon ? "latitude=" + Prefs.lat.toFixed(2) + "&longitude=" + Prefs.lon.toFixed(2) : ""
    readonly property int period: (Power.saver ? 60 : 30) * 60000

    // Asks again when the last answer is old or for another place. Timers stand still while the laptop sleeps, so this
    // also runs after unlocking and when the Wi-Fi comes back.
    function check() {
        if (place && !Panels.locked && (now?.place !== place || Date.now() - now.at > period - 60000)) ask.running = true;
    }
    onPlaceChanged: check()
    Connections { target: Panels; function onLockedChanged() { root.check(); } }
    Connections { target: Net; function onWifiNameChanged() { root.check(); } }
    Timer { interval: root.period; running: true; repeat: true; onTriggered: root.check() }

    Process {
        id: ask
        command: ["curl", "--silent", "--fail", "--max-time", "20", "https://api.open-meteo.com/v1/forecast?" + root.place
            + "&current=temperature_2m,weather_code,is_day,wind_speed_10m&daily=temperature_2m_max,temperature_2m_min&forecast_days=1&timezone=auto"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (!text) return;
                const { current, daily } = JSON.parse(text);
                root.now = {
                    at: Date.now(), place: root.place, code: current.weather_code, night: !current.is_day,
                    temperature: Math.round(current.temperature_2m), wind: Math.round(current.wind_speed_10m),
                    high: Math.round(daily.temperature_2m_max[0]), low: Math.round(daily.temperature_2m_min[0])
                };
                saved.setText(JSON.stringify(root.now));
            }
        }
    }

    FileView {
        id: saved
        path: root.cache + "/cave/weather.json"
        blockLoading: true
        printErrors: false
    }
    // Finds the place of a city by its name.
    property string problem: ""
    function look(city) {
        problem = "looking ...";
        search.command = ["curl", "--silent", "--fail", "--max-time", "20", "--get", "--data-urlencode", "name=" + city,
            "https://geocoding-api.open-meteo.com/v1/search?count=1&language=en"];
        search.running = true;
    }
    Process {
        id: search
        stdout: StdioCollector {
            onStreamFinished: {
                const at = text ? JSON.parse(text).results?.[0] : null;
                root.problem = at ? "" : text ? "no city of that name" : "no answer, is the network on?";
                if (!at) return;
                Prefs.city = [at.name, at.country].filter(Boolean).join(", ");
                Prefs.lat = at.latitude;
                Prefs.lon = at.longitude;
            }
        }
    }
    Component.onCompleted: {
        try { now = JSON.parse(saved.text()); } catch (e) {} // none yet
        check();
    }
}
