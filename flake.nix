{
  description = "den: Flox-style stacked Nix + direnv developer environment CLI";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    multiverse.url = "github:fzakaria/nixpkgs-multiverse";
    direnv-instant.url = "github:Mic92/direnv-instant";
  };

  nixConfig = {
    extra-substituters = [ "https://cache.nixos.org" "https://rogernavelsaker.cachix.org" ];
    extra-trusted-public-keys = [ "rogernavelsaker.cachix.org-1:n1DtzMNhA9Rz4Kg3xlXOi/KceULu8VrMbs9WXyMFQNQ=" ];
  };

  outputs = { self, nixpkgs, multiverse, direnv-instant }:
    let
      systems = [ "x86_64-linux" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
      packagesFor = system:
        let
          pkgs = import nixpkgs { inherit system; };
          mvs = multiverse.packages.${system}.default or multiverse.packages.${system}.mvs;
          den = pkgs.rustPlatform.buildRustPackage {
            pname = "den";
            version = "0.1.0";
            src = pkgs.fetchFromGitHub {
              owner = "RogerNavelsaker";
              repo = "den";
              rev = "d68e15e";
              hash = "sha256-/KkXwnOvWeqAwYG3w8JpHskfLpYtAsZse4NK4GgQvJU=";
            };
            cargoHash = "sha256-ar1Bhe86uoSzmF8F+kNp6lncIlqDO3cISiq7WNPCWuY=";
            nativeBuildInputs = [ pkgs.makeWrapper ];
            postInstall = ''
              wrapProgram $out/bin/den --prefix PATH : ${pkgs.lib.makeBinPath [ mvs pkgs.direnv direnv-instant.packages.${system}.default ]}
            '';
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
