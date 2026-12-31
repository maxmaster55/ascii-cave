# pkgs.firefox.override (ascii-cave.lib.firefoxLook pkgs)
# Firefox loads ~/.config/firefox-look/look.css, and again whenever it changes.
pkgs: {
  # look.js needs more rights than Firefox gives such files by default
  extraAutoConfig = ''pref("general.config.sandbox_enabled", false);'';
  extraPrefsFiles = [
    (pkgs.replaceVars ../firefox/look.js {
      # Prints a line for each change in the given folders. Its input closes when Firefox
      # ends, also after a crash, and then it ends too.
      watcher = pkgs.writeShellScript "firefox-look-watcher" ''
        ${pkgs.inotify-tools}/bin/inotifywait --monitor --quiet \
          --event close_write,create,moved_to,delete "$@" &
        ${pkgs.coreutils}/bin/cat >/dev/null
        kill $!
      '';
    })
  ];
}
