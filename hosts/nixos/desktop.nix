{ ... }:

{
  imports = [ ./de.nix ];

  services.xserver = {
    enable = true;
    xkb = {
      layout = "us";
      variant = "";
    };
    exportConfiguration = true;
    desktopManager.runXdgAutostartIfNone = true;
  };

  services.gnome.gcr-ssh-agent.enable = false;
}
