{ rikka, users, ... }:

let
  flake = "${users.crow.homeDirectory}/dotfiles";
in
{
  imports = [
    rikka.nixosModules.default
    ../rikka
  ];

  rikka = {
    enable = true;
    configuration = {
      inherit flake;
      modules = "${flake}/hosts/nixos/rikka";
    };
  };
}
