{ config, ... }:

{
  services.displayManager.generic.preStart = ''
    ${config.systemd.package}/bin/loginctl list-users --no-legend | while read -r uid _; do
      if [ "$uid" -ge 1000 ]; then
        ${config.systemd.package}/bin/loginctl terminate-user "$uid"
      fi
    done
  '';

  services.displayManager.sddm = {
    enable = true;
    theme = "breeze";
    wayland = {
      enable = true;
      compositor = "kwin";
    };
  };
}
