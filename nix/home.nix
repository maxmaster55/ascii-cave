# Home Manager module: `programs.ascii-cave.enable = true;`
self:
{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.programs.ascii-cave;
  lookFolder = "${config.xdg.stateHome}/cave/look";
  # Each line: where an app reads its colours, and the file in apps/
  links = map (lib.splitString " ") (
    lib.filter (line: line != "") (lib.splitString "\n" (builtins.readFile ../apps/links))
  );
in
{
  options.programs.ascii-cave = {
    enable = lib.mkEnableOption "the ASCII cave desktop shell for niri";
    package = lib.mkOption {
      type = lib.types.package;
      default = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
      defaultText = lib.literalExpression "ascii-cave.packages.\${system}.default";
      apply = package: package.override { inherit (cfg) live; };
      description = "The ascii-cave package.";
    };
    live = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "/home/me/ascii-cave";
      description = "A clone of the repository to run the shell from, so that a saved edit shows at once.";
    };
    environment = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = { };
      example = {
        CAVE_SCREEN = "DP-1";
      };
      description = "More variables for the shell. The README lists them.";
    };
    pointer = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Whether to use the cave's mouse pointer.";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [ cfg.package ];
    systemd.user.packages = [ cfg.package ];

    xdg.configFile = {
      "niri/cave.kdl".source = lib.mkDefault "${cfg.package}/share/ascii-cave/niri.kdl";
      "systemd/user/cave-shell.service.d/environment.conf" = lib.mkIf (cfg.environment != { }) {
        text = ''
          [Service]
          ${lib.concatStringsSep "\n" (
            lib.mapAttrsToList (name: value: ''Environment="${name}=${value}"'') cfg.environment
          )}
        '';
      };
    }
    // lib.listToAttrs (
      map (
        link:
        lib.nameValuePair (lib.elemAt link 0) {
          source = config.lib.file.mkOutOfStoreSymlink "${lookFolder}/${lib.elemAt link 1}";
        }
      ) links
    );

    # For programs that only know the theme's name at their start. niri and GTK get one
    # named after its colour, because they reload only for a new name.
    home.pointerCursor = lib.mkIf cfg.pointer {
      name = "cave";
      size = lib.mkDefault 16;
      gtk.enable = lib.mkDefault true;
      package = pkgs.runCommand "cave-cursor" { } ''
        mkdir -p $out/share/icons
        ln -s ${lookFolder}/cursor $out/share/icons/cave
      '';
    };

    # After dconfSettings, which would set the pointer back.
    home.activation.caveLook = lib.hm.dag.entryAfter [ "linkGeneration" "dconfSettings" ] ''
      run ${lib.getExe cfg.package} look
    '';
  };
}
