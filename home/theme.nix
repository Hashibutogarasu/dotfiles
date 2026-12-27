{
  pkgs,
  kde-blur,
  linux-wallpaperengine-kde,
  ...
}:

{
  home.packages = [
    (pkgs.kdePackages.callPackage "${kde-blur}/nix/package.nix" { })
    (linux-wallpaperengine-kde.packages.${pkgs.stdenv.hostPlatform.system}.default.override {
      withEditor = false;
    })
  ];
}
