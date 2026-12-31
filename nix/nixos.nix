# NixOS module: what the shell needs from the system. `programs.ascii-cave.enable = true;`
{
  config,
  lib,
  pkgs,
  ...
}:

{
  options.programs.ascii-cave.enable = lib.mkEnableOption "what the ASCII cave desktop shell needs from the system";

  config = lib.mkIf config.programs.ascii-cave.enable {
    programs.niri.enable = lib.mkDefault true;
    security.pam.services.swaylock = { }; # without it the lock screen could not check a password
    services.upower.enable = lib.mkDefault true;
    services.power-profiles-daemon.enable = lib.mkDefault true;
    networking.networkmanager.enable = lib.mkDefault true;
    hardware.bluetooth.enable = lib.mkDefault true;
    services.pipewire = {
      enable = lib.mkDefault true;
      pulse.enable = lib.mkDefault true;
    };
    programs.dconf.enable = lib.mkDefault true;
    fonts.packages = [ pkgs.nerd-fonts.jetbrains-mono ];
  };
}
