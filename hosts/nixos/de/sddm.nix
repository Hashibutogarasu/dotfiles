{ ... }:

{
  services.displayManager.sddm = {
    enable = true;
    theme = "breeze";
    wayland = {
      enable = true;
      compositor = "kwin";
    };
  };
}
