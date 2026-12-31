{
  description = "An ASCII art desktop shell for niri: a cave lit by a campfire, drawn in letters";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      systems = nixpkgs.lib.genAttrs [
        "x86_64-linux"
        "aarch64-linux"
      ];
    in
    {
      packages = systems (system: {
        default = nixpkgs.legacyPackages.${system}.callPackage ./nix/package.nix { };
      });
      homeModules.default = import ./nix/home.nix self;
      nixosModules.default = ./nix/nixos.nix;

      # For `pkgs.firefox.override`: Firefox then follows the accent while it runs.
      lib.firefoxLook = import ./nix/firefox.nix;
    };
}
