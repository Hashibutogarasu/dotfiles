{ config, pkgs, ... }:

let
  hostGraphics = import /etc/nixos/graphicboard.nix { inherit config pkgs; };
in
{
  hardware.graphics.enable = true;

  services.xserver = {
    videoDrivers = [
      "modesetting"
      "nvidia"
    ];
    deviceSection = ''
      Option "Coolbits" "4"
    '';
  };

  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = false;
    open = true;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.production;
    nvidiaPersistenced = true;
    prime = {
      offload.enable = true;
      inherit (hostGraphics.hardware.nvidia.prime) intelBusId nvidiaBusId;
    };
  };

  environment.sessionVariables = {
    __NV_PRIME_RENDER_OFFLOAD = "1";
    __NV_PRIME_RENDER_OFFLOAD_PROVIDER = "NVIDIA-G0";
    __GLX_VENDOR_LIBRARY_NAME = "nvidia";
    __VK_LAYER_NV_optimus = "NVIDIA_only";
  };

  boot.extraModulePackages = [ config.boot.kernelPackages.msi-ec ];
  boot.kernelModules = [ "msi-ec" ];
}
