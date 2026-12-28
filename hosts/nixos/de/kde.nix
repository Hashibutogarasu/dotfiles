{ lib, pkgs, ... }:

let
  apps = [
    "dolphin"
    "konsole"
    "kate"
    "kwrite"
    "okular"
    "gwenview"
    "ark"
    "spectacle"
    "kcalc"
    "systemsettings"
    "kinfocenter"
    "plasma-systemmonitor"
    "elisa"
    "khelpcenter"
  ];
in
{
  imports = [ ../../applications/kwi.nix ];

  nixpkgs.overlays = [
    (final: prev: {
      kdePackages =
        prev.kdePackages
        // lib.genAttrs (builtins.filter (name: prev.kdePackages ? ${name}) apps) (
          name: import ./only-show-in.nix { pkgs = prev; } "KDE" prev.kdePackages.${name}
        );
    })
  ];

  services.desktopManager.plasma6.enable = true;

  programs.kde-pim.enable = false;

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

  environment.etc."xdg/autostart/org.kde.discover.notifier.desktop".text = ''
    [Desktop Entry]
    Hidden=true
  '';

  environment.etc."xdg/discoverrc".text = ''
    [Software]
    UseUnattendedUpdates=false
  '';

  environment.etc."xdg/konsolerc".text = ''
    [Desktop Entry]
    DefaultProfile=Noto.profile
  '';

  environment.systemPackages = [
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
    (pkgs.runCommand "konsole-noto-profile" { } ''
      mkdir -p $out/share/konsole
      cat > $out/share/konsole/Noto.profile <<'EOF'
      [Appearance]
      Font=JetBrains Mono,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1

      [General]
      Name=Noto
      Parent=FALLBACK/
      EOF
    '')
  ];
}
