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
              rev = "d8ff4cf";
              hash = "sha256-xgv+uWHJBunsWvvIBY5owWNT/QCLejVx4Og4SVLmVvg=";
            };
            cargoHash = "sha256-L8jH7QGN7M6LcoSk3kpwD5cHFEcVRvxSmOR+WU29St4=";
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
