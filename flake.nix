{
  description = "Iron-E's dotfiles";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs-vimix.url = "github:nixos/nixpkgs/e2587caef70cea85dd97d7daab492899902dbf5d";
    nix.url = "github:nixos/nixpkgs/a84ebe20c6bc2ecbcfb000a50776219f48d134cc";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixgl = {
      # required for wezterm
      url = "github:nix-community/nixGL";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    kzf = {
      url = "github:Iron-E/kzf";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # overlays

    mise = {
      url = "github:jdx/mise";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # non-flakes

    i3blocks-contrib = {
      flake = false;
      url = "github:vivien/i3blocks-contrib";
    };
    i3switch = {
      flake = false;
      url = "github:lokeshlkr/i3switch";
    };
    yazi-relative-motions = {
      flake = false;
      url = "github:dedukun/relative-motions.yazi";
    };
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      home-manager,
      ...
    }:
    let
      inherit (self) outputs;
      lib = import ./lib nixpkgs.lib;
    in
    {
      inherit lib;

      # allows nixOS config to use home-manager as a nixOS module
      hosts = ./home-manager/hosts;

      # Accessible through 'nix build', 'nix shell', etc
      packages = lib.systems.genValues (
        system:
        nixpkgs.lib.mergeAttrsList [
          # Custom packages
          (import ./pkgs {
            pkgs = nixpkgs.legacyPackages.${system};
            util = lib;
          })

          # `nix run .#home-manager`
          { home-manager = home-manager.packages.${system}.default; }
        ]
      );

      # Formatter for your nix files, available through 'nix fmt'
      formatter = lib.systems.genValues (system: nixpkgs.legacyPackages.${system}.nixfmt-tree);

      # Your custom packages and modifications, exported as overlays
      overlays = import ./overlays inputs;

      # Reusable home-manager modules you might want to export. Usually things you would upstream into home-manager
      homeManagerModules = import ./home-manager/modules { util = lib; };

      homeConfigurations =
        builtins.mapAttrs
          (
            name: # string
            system: # string
            let
              # foo@bar -> [ "foo" "bar" ]
              nameParts = nixpkgs.lib.splitString "@" name;
              # ./home-manager/hosts/bar/foo
              hostModule = ./home-manager/hosts/${builtins.elemAt nameParts 1}/${builtins.elemAt nameParts 0};
            in
            home-manager.lib.homeManagerConfiguration {
              pkgs = nixpkgs.legacyPackages.${system};

              modules = [ hostModule ] ++ (builtins.attrValues outputs.homeManagerModules);

              extraSpecialArgs = {
                inherit inputs outputs;
                isNixOS = false;
              };
            }
          )
          {
            "iron-e@origin" = "x86_64-linux";
            "iron-e@garuda" = "aarch64-darwin";
          };
    };
}
