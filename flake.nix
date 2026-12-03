{
  description = "UaiTex - Editor LaTeX offline e multiplataforma (Uai Física)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
      uaitex = pkgs.callPackage ./package.nix { };
    in
    {
      packages.${system} = {
        default = uaitex;
        uaitex = uaitex;
      };

      apps.${system}.default = {
        type = "app";
        program = "${uaitex}/bin/uaitex";
        meta = uaitex.meta;
      };

      overlays.default = final: prev: {
        uaitex = final.callPackage ./package.nix { };
      };
    };
}

