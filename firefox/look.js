// Loads the look of the desktop session into Firefox, and again whenever it changes.
// The interface: any CSS in ~/.config/firefox-look/look.css. Write or replace that file
// and Firefox shows it at once; without the file it looks as usual.
try {
  const { Subprocess } = ChromeUtils.importESModule("resource://gre/modules/Subprocess.sys.mjs");
  const { IOUtils } = Cu.getGlobalForObject(Subprocess); // missing in this kind of file
  const sheets = Cc["@mozilla.org/content/style-sheet-service;1"].getService(Ci.nsIStyleSheetService);
  const home = Services.dirsvc.get("Home", Ci.nsIFile).path;
  const folder = `${Services.env.get("XDG_CONFIG_HOME") || `${home}/.config`}/firefox-look`;
  const state = `${Services.env.get("XDG_STATE_HOME") || `${home}/.local/state`}/cave`;
  let current = null;

  async function load() {
    const css = await IOUtils.readUTF8(`${folder}/look.css`).catch(() => "");
    // As data, because the processes that draw pages may not read files
    const next = css && Services.io.newURI(`data:text/css;charset=utf-8,${encodeURIComponent(css)}`);
    if (next && current?.equals(next)) return;
    if (current) sheets.unregisterSheet(current, sheets.USER_SHEET);
    if (next) sheets.loadAndRegisterSheet(next, sheets.USER_SHEET);
    current = next || null;
  }

  // look.css is a link into the state folder, where a new accent replaces what it points to.
  async function watch() {
    const folders = [];
    for (const path of [folder, state]) if (await IOUtils.exists(path)) folders.push(path);
    if (!folders.length) return;
    const watcher = await Subprocess.call({ command: "@watcher@", arguments: folders });
    while (await watcher.stdout.readString()) await load();
  }

  Services.obs.addObserver(() => load().then(watch).catch(Cu.reportError), "final-ui-startup");
} catch (error) {
  Cu.reportError(error);
}
