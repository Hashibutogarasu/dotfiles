{
  description = "NixOS and Home Manager configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/19160084b0cc42000496021458929aa1b5c34f81";
    home-manager = {
      url = "github:nix-community/home-manager/295f61acff826eaff102259e13a929d6d35bea12";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixvim.url = "github:nix-community/nixvim/7d41d2cb455a3f1426e36339832b032731ef7d8b";
    kwi = {
      url = "git+https://github.com/KDE/kwi";
      flake = false;
    };
    kde-blur = {
      url = "git+https://github.com/Hashibutogarasu/kde-blur-nix?ref=feat/plasma-6.8-support";
      flake = false;
    };
    linux-wallpaperengine-kde = {
      url = "git+https://github.com/Hashibutogarasu/linux-wallpaperengine-kde?submodules=1";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    ghostty = {
      url = "git+https://github.com/ghostty-org/ghostty";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      home-manager,
      nixvim,
      kwi,
      kde-blur,
      linux-wallpaperengine-kde,
      ghostty,
      ...
    }:
    let
      system = "x86_64-linux";

      users = {
        crow = {
          name = "crow";
          description = "crow";
          homeDirectory = "/home/crow";
        };
      };
    in
    {
      homeModules.claude = ./home/claude.nix;

      packages.${system}.ssh-utils =
        nixpkgs.legacyPackages.${system}.callPackage ./ssh/utils/package.nix
          { };

      nixosConfigurations."nixos" = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = {
          inherit
            users
            nixvim
            kwi
            ghostty
            ;
        };
        modules = [
          ./hosts/nixos
          home-manager.nixosModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              backupFileExtension = "backup";
              sharedModules = [ nixvim.homeModules.nixvim ];
              extraSpecialArgs = { inherit users kde-blur linux-wallpaperengine-kde; };
              users.${users.crow.name} = import ./home;
            };
          }
        ];
      };

      homeConfigurations.${users.crow.name} = home-manager.lib.homeManagerConfiguration {
        pkgs = nixpkgs.legacyPackages.${system};
        extraSpecialArgs = {
          inherit
            home-manager
            users
            kde-blur
            linux-wallpaperengine-kde
            ;
        };
        modules = [
          nixvim.homeModules.nixvim
          ./home
          ./home/standalone.nix
          { nixpkgs.config.allowUnfree = true; }
        ];
      };
    };
}
