sources:
{ lib, pkgs, ... }:
let
  inherit (pkgs.stdenv.hostPlatform) system;

  flakes = lib.mapAttrsToList (name: source: {
    inherit name source;
    flake = builtins.getFlake source.locked;
  }) (lib.filterAttrs (_: source: source ? locked) sources);

  path = lib.splitString ".";

  gone = name: wanted: throw "${wanted} is not in the repository ${name}; remove it in Packages";

  packages =
    {
      name,
      source,
      flake,
    }:
    let
      repos =
        (import flake {
          inherit pkgs;
          nurpkgs = pkgs;
        }).repos;
      offered = flake.legacyPackages.${system} or { } // flake.packages.${system} or { };
      find =
        attribute:
        if source.nur or false then
          lib.attrByPath (path attribute) (gone name attribute) repos
        else
          offered.${attribute} or (gone name attribute);
    in
    map find (source.packages or [ ]);

  modules =
    {
      name,
      source,
      flake,
    }:
    map (module: flake.nixosModules.${module} or (gone name module)) (
      lib.attrNames (source.features or { })
    );

  switches =
    { source, ... }:
    map (option: lib.setAttrByPath (path option) true) (
      lib.concatLists (lib.attrValues (source.features or { }))
    );

  kernel =
    {
      name,
      source,
      flake,
    }:
    lib.optional (source ? kernel) {
      boot.kernelPackages = lib.mkForce (
        flake.legacyPackages.${system}.${source.kernel} or (gone name source.kernel)
      );
    };

  caches = lib.concatMap (source: lib.attrsToList (source.caches or { })) (lib.attrValues sources);
in
{
  imports = lib.concatMap modules flakes;

  config = lib.mkMerge (
    [
      {
        environment.systemPackages = lib.concatMap packages flakes;
        nix.settings.substituters = map (cache: cache.name) caches;
        nix.settings.trusted-public-keys = lib.concatMap (cache: cache.value) caches;
      }
    ]
    ++ lib.concatMap switches flakes
    ++ lib.concatMap kernel flakes
  );
}
