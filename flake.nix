{
  description = "Muninn: the mnnn TUI/CLI (prebuilt release)";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "aarch64-darwin" ];
      forAll = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      # The prebuilt release in packaging/nix/release.json. The Flutter workbench (muninn-app)
      # is not in the flake yet.
      packages = forAll (pkgs: rec {
        muninn = pkgs.callPackage ./packaging/nix/package.nix { };
        default = muninn;
      });

      apps = forAll (pkgs: {
        default = {
          type = "app";
          program = "${self.packages.${pkgs.stdenv.hostPlatform.system}.muninn}/bin/mnnn";
          meta.description = "Muninn's TUI/CLI";
        };
      });
    };
}
