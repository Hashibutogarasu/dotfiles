{ ... }:

{
  imports = [
    /etc/nixos/hardware-configuration.nix
    ./core.nix
    ./time.nix
    ./build.nix
    ./graphics.nix
    ./desktop.nix
    ./fonts.nix
    ./apps.nix
    ./services.nix
    ./warp.nix
    ./dev.nix
    ./nix-ld.nix
    ../partition.nix
    ../1Password.nix
  ];
}
