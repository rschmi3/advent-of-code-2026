{
  description = "Zig development shell for Advent of Code 2026";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    zig-overlay.url = "github:mitchellh/zig-overlay";
    zig-overlay.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = { nixpkgs, zig-overlay, ... }: {
    devShells = builtins.mapAttrs (
      system: zigPackages:
      let
        pkgs = nixpkgs.legacyPackages.${system};
      in
      {
        default = nixpkgs.legacyPackages.${system}.mkShell {
          packages = [
            zigPackages.default
            pkgs.zls_0_17
          ];
        };
      }
    ) zig-overlay.packages;
  };
}
