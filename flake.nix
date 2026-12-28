{
  description = "Boxxy Mini - A fast, GPU-drawn Linux terminal written in Blood";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
  };

  outputs =
    { self, nixpkgs, ... }:
    let
      # Blood and wgpu-native are pinned for x86_64 only, see tools/setup.sh.
      system = "x86_64-linux";
      gitHash = self.shortRev or self.dirtyShortRev or "unknown";
      boxxy-mini = nixpkgs.legacyPackages.${system}.callPackage ./nix/package.nix { inherit gitHash; };
    in
    {
      packages.${system} = {
        default = boxxy-mini;
        inherit boxxy-mini;
      };

      overlays.default = final: prev: {
        boxxy-mini = final.callPackage ./nix/package.nix { inherit gitHash; };
      };
    };
}
