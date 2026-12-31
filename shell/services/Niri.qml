// Workspaces, windows and keyboard layout, from `niri msg --json event-stream`, which sends the full state first and
// then every change.
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: root

    property var workspaces: []     // sorted by idx: { id, idx, output, active, focused, occupied }
    property var windows: []        // on the active workspace of the main screen, left to right: { id, title, appId, focused }
    property string title: ""       // of the focused window
    property string appId: ""
    property var layouts: []
    property int layoutIndex: 0
    readonly property string layout: (layouts[layoutIndex] ?? "").slice(0, 2).toLowerCase() // short, for the bar
    property bool overview: false
    readonly property bool covered: windows.length > 0
    property string panel: ""       // the output with the cave, as in Theme.laptop

    // One `niri msg action`, for example action(["focus-workspace", "2"]).
    function action(args) { Quickshell.execDetached(["niri", "msg", "action", ...args]); }

    // As niri sent them, by id.
    property var spaces: ({})
    property var apps: ({})

    function byId(list) {
        const map = {};
        for (const item of list) map[item.id] = item;
        return map;
    }
    // Floating windows have no place in the row and come last.
    function place(w) {
        const at = w.layout?.pos_in_scrolling_layout;
        return at ? at[0] * 100 + at[1] : 1e6 + w.id;
    }
    // Many events change nothing that is shown, and a new list makes everything on screen that uses it start over.
    function set(name, list) { if (JSON.stringify(root[name]) !== JSON.stringify(list)) root[name] = list; }

    function publish() {
        const all = Object.values(spaces).sort((a, b) => a.idx - b.idx);
        const open = Object.values(apps);
        const outputs = all.map(w => w.output).filter(o => o);
        panel = outputs.find(o => o === Quickshell.env("CAVE_SCREEN")) ?? outputs.find(o => o.startsWith("eDP")) ?? outputs[0] ?? "";
        const shown = all.find(w => w.output === panel && w.is_active);
        const focused = open.find(w => w.is_focused);

        set("workspaces", all.map(w => ({ id: w.id, idx: w.idx, output: w.output, active: w.is_active, focused: w.is_focused,
            occupied: open.some(app => app.workspace_id === w.id) })));
        set("windows", open.filter(w => shown && w.workspace_id === shown.id).sort((a, b) => place(a) - place(b))
            .map(w => ({ id: w.id, title: w.title ?? "", appId: w.app_id ?? "", focused: w.is_focused })));
        title = focused?.title ?? "";
        appId = focused?.app_id ?? "";
    }
    function focusOnly(id) { for (const w of Object.values(apps)) w.is_focused = w.id === id; }

    function handle(line) {
        const [name, e] = Object.entries(JSON.parse(line))[0];
        switch (name) {
        case "WorkspacesChanged":
            spaces = byId(e.workspaces);
            break;
        case "WorkspaceActivated": {
            const output = spaces[e.id]?.output;
            for (const w of Object.values(spaces)) {
                if (w.output === output) w.is_active = w.id === e.id;
                if (e.focused) w.is_focused = w.id === e.id;
            }
            break;
        }
        case "WindowsChanged":
            apps = byId(e.windows);
            break;
        case "WindowOpenedOrChanged":
            apps[e.window.id] = e.window;
            if (e.window.is_focused) focusOnly(e.window.id);
            break;
        case "WindowClosed":
            delete apps[e.id];
            break;
        case "WindowFocusChanged":
            focusOnly(e.id);
            break;
        case "WindowLayoutsChanged":
            for (const [id, layout] of e.changes) if (apps[id]) apps[id].layout = layout;
            break;
        case "KeyboardLayoutsChanged":
            layouts = e.keyboard_layouts.names;
            layoutIndex = e.keyboard_layouts.current_idx;
            return;
        case "KeyboardLayoutSwitched":
            layoutIndex = e.idx;
            return;
        case "OverviewOpenedOrClosed":
            overview = e.is_open;
            return;
        default:
            return;
        }
        publish();
    }

    Watch {
        command: ["niri", "msg", "--json", "event-stream"]
        onLine: text => root.handle(text)
    }
}
