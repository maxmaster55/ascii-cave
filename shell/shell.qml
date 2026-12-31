// The cave shell: everything the ASCII desktop shows, in one program. Panels load only while they are open.
import Quickshell
import qs.settings

ShellRoot {
    Kindle {} // first, so that it hides the desktop from the start
    Desktop {}
    Bar {}
    Osd {}
    Charger {}
    Toasts {}
    Lock {}
    LazyLoader { active: Panels.launcher; Launcher {} }
    LazyLoader { active: Panels.control; Control {} }
    LazyLoader { active: Panels.pop !== ""; Drop {} }
    LazyLoader { active: Panels.settings; Settings {} }
}
