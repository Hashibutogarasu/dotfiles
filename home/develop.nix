{ config, lib, pkgs, ... }:

{
  home.packages = with pkgs; [
    nixd
    nixfmt
    espflash
    android-tools
    rustup
    cmake
    bun
  ];

  home.activation.rustupInit = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    ${pkgs.rustup}/bin/rustup default stable
  '';
}
