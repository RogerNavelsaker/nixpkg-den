{
  description = "den: Flox-style stacked Nix + direnv developer environment CLI";

  nixConfig = {
    extra-substituters = [ "https://cache.nixos.org" "https://rogernavelsaker.cachix.org" ];
    extra-trusted-public-keys = [ "rogernavelsaker.cachix.org-1:n1DtzMNhA9Rz4Kg3xlXOi/KceULu8VrMbs9WXyMFQNQ=" ];
  };

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
      packagesFor = system:
        let
          pkgs = import nixpkgs { inherit system; };
          den = pkgs.rustPlatform.buildRustPackage {
            pname = "den";
            version = "0.1.0";
            src = pkgs.fetchFromGitHub {
              owner = "RogerNavelsaker";
              repo = "den";
              rev = "6d398d4";
              hash = "sha256-G/fs40nwVBpLVPc5Mu8GRD5GcYuiQ6yzb6OwIctW4F0=";
            };
            cargoHash = "sha256-2/t6yiIjeK1+6XyF6lqlm8oyX4jVkXdfa/tRbc7MvcU=";
            meta = {
              description = "Flox-style stacked Nix + direnv developer environment CLI";
              license = with pkgs.lib.licenses; [ mit asl20 ];
              mainProgram = "den";
            };
          };
        in { inherit den; };
    in {
      packages = forAllSystems (system: packagesFor system // { default = (packagesFor system).den; });
      apps = forAllSystems (system: {
        default = { type = "app"; program = "${(packagesFor system).den}/bin/den"; };
        den = { type = "app"; program = "${(packagesFor system).den}/bin/den"; };
      });
      checks = forAllSystems (system: packagesFor system);
    };
}
