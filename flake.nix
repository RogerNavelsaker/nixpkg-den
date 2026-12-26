{
  description = "den: Flox-style stacked Nix + direnv developer environment CLI";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    multiverse.url = "github:fzakaria/nixpkgs-multiverse";
    direnv-instant = {
      url = "github:Mic92/direnv-instant";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  nixConfig = {
    extra-substituters = [ "https://cache.nixos.org" "https://rogernavelsaker.cachix.org" ];
    extra-trusted-public-keys = [ "rogernavelsaker.cachix.org-1:n1DtzMNhA9Rz4Kg3xlXOi/KceULu8VrMbs9WXyMFQNQ=" ];
  };

  outputs = { self, nixpkgs, multiverse, direnv-instant }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "aarch64-darwin" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
      packagesFor = system:
        let
          pkgs = import nixpkgs { inherit system; };
          mvs = multiverse.packages.${system}.mvs;
          den = pkgs.rustPlatform.buildRustPackage {
            pname = "den";
            version = "0.3.0";
            src = pkgs.fetchFromGitHub {
              owner = "RogerNavelsaker";
              repo = "den";
              rev = "578ef5a40f77959cfe9658ffb3691d92165006f1";
              hash = "sha256-ze95tkFThi2kwTwvFlSSzoYWYJmUiFY6RpROkDNevkY=";
            };
            cargoHash = "sha256-CPvsqNLeuwZt4GsTHBoJCr03cO2QwCCifWYhngI9hqE=";
            nativeBuildInputs = [ pkgs.makeWrapper ];
            nativeCheckInputs = [ pkgs.git ];
            # upstream test needs touch in /usr/bin:/bin, absent in nix sandbox
            checkFlags = [ "--skip=empty_editor_falls_back_to_vi" ];
            postInstall = ''
              wrapProgram $out/bin/den --suffix PATH : ${pkgs.lib.makeBinPath [ mvs pkgs.direnv direnv-instant.packages.${system}.default pkgs.secretspec pkgs.process-compose pkgs.just ]}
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
