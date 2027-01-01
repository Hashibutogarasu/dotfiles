{
  imports = [
    ./apps.nix
    ./boot.nix
    ./desktop.nix
    ./ime.nix
    ./integration.nix
    ./nix.nix
    ./packages.nix
    ./settings.nix
    (import ./load-sources.nix (import ./sources.nix))
    ./system.nix
  ];
}
