{
  pkgs,
  kde-blur,
  ...
}:

{
  home.packages = [
    (pkgs.kdePackages.callPackage "${kde-blur}/nix/package.nix" { })
  ];
}
