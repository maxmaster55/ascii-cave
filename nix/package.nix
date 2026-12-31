{
  lib,
  stdenvNoCC,
  makeWrapper,
  nodejs,
  qt6,
  brightnessctl,
  cava,
  coreutils,
  curl,
  dconf,
  gnused,
  iproute2,
  libnotify,
  procps,
  python3,
  quickshell,
  swayidle,
  swaylock,
  systemd,
  wireplumber,
  wlsunset,
  xcursorgen,
  # The path of a clone: the shell then runs from there, and a saved edit shows at once.
  # Only the shaders still come from this package.
  live ? null,
}:

stdenvNoCC.mkDerivation {
  pname = "ascii-cave";
  version = "0.1.0";
  src = lib.fileset.toSource {
    root = ../.;
    fileset = lib.fileset.unions [
      ../Makefile
      ../apps
      ../bin
      ../cursor-names.json
      ../cursor.py
      ../decode.glsl
      ../look.json
      ../look.py
      ../niri.kdl
      ../shell
      ../systemd
      ../world
    ];
  };

  nativeBuildInputs = [
    makeWrapper
    nodejs
    qt6.qtshadertools
  ];
  dontWrapQtApps = true;
  makeFlags = [
    "PREFIX=$(out)"
    "SWAYIDLE=${lib.getExe swayidle}"
  ];

  postInstall = ''
    wrapProgram $out/bin/cave \
      --prefix PATH : ${
        lib.makeBinPath [
          brightnessctl
          cava
          coreutils
          curl
          dconf
          gnused
          iproute2
          libnotify
          procps
          python3
          quickshell
          swaylock
          systemd
          wireplumber
          wlsunset
          xcursorgen
        ]
      } ${
        lib.optionalString (
          live != null
        ) "--set CAVE_HOME ${live} --set CAVE_WORLD $out/share/ascii-cave/built"
      }
  '';

  meta = {
    description = "An ASCII art desktop shell for niri: a cave lit by a campfire, drawn in letters";
    homepage = "https://github.com/maxmaster55/ascii-cave";
    license = lib.licenses.gpl3Plus;
    mainProgram = "cave";
    platforms = lib.platforms.linux;
  };
}
