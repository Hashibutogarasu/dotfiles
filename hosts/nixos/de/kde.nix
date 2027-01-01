{ lib, pkgs, ... }:

let
  hiddenApps = [
    "org.kde.kinfocenter"
    "org.kde.kmenuedit"
    "org.kde.kwalletmanager"
    "org.kde.plasma-systemmonitor"
    "org.kde.plasma.emojier"
  ];

  hideApp =
    id:
    lib.hiPrio (
      pkgs.writeTextDir "share/applications/${id}.desktop" ''
        [Desktop Entry]
        Type=Application
        Name=${id}
        NoDisplay=true
      ''
    );
in
{
  imports = [ ../../applications/kwi.nix ];

  nixpkgs.overlays = [
    (final: prev: {
      kdePackages =
        prev.kdePackages
        // lib.genAttrs [ "dolphin" "spectacle" "systemsettings" ] (
          name: import ./only-show-in.nix { pkgs = prev; } "KDE" prev.kdePackages.${name}
        );
    })
  ];

  services.desktopManager.plasma6.enable = true;

  environment.plasma6.excludePackages = with pkgs.kdePackages; [
    ark
    discover
    elisa
    gwenview
    kate
    khelpcenter
    konsole
    okular
    qrca
  ];

  programs.kde-pim.enable = false;

  xdg.portal.configPackages = [ pkgs.kdePackages.plasma-workspace ];
  xdg.icons.fallbackCursorThemes = [ "breeze_cursors" ];

  environment.etc."xdg/kdeglobals".text = ''
    [General]
    ColorScheme=BreezeDark
    TerminalApplication=kwi
    TerminalService=org.kde.kwi.desktop
    fixed=JetBrains Mono,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1
    font=JetBrains Mono,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1
    menuFont=JetBrains Mono,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1
    toolBarFont=JetBrains Mono,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1
    smallestReadableFont=JetBrains Mono,8,-1,5,400,0,0,0,0,0,0,0,0,0,0,1

    [KDE]
    LookAndFeelPackage=org.kde.breezedark.desktop
  '';

  environment.systemPackages = map hideApp hiddenApps ++ [
    (pkgs.writeShellScriptBin "restart-shell" ''
      pid=$(pgrep -x plasmashell || true)
      if [ -n "$pid" ]; then
        kquitapp6 plasmashell
        tail --pid="$pid" -f /dev/null
      fi
      setsid plasmashell >/dev/null 2>&1 &
    '')

    (pkgs.writeShellScriptBin "reset-shell" ''
      pid=$(pgrep -x plasmashell || true)
      if [ -n "$pid" ]; then
        kquitapp6 plasmashell
        tail --pid="$pid" -f /dev/null
      fi
      rm -f "''${XDG_CONFIG_HOME:-$HOME/.config}/plasma-org.kde.plasma.desktop-appletsrc"
      setsid plasmashell >/dev/null 2>&1 &
    '')
  ];
}
