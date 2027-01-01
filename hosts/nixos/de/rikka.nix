{ rikka, ... }:

{
  imports = [ rikka.nixosModules.default ];

  rikka = {
    enable = true;
    configuration.flake = null;
  };
}
