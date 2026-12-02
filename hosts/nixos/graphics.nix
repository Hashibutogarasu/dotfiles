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

  environment.systemPackages = [ pkgs.fw-fanctrl ];

  hardware.fw-fanctrl = {
    enable = true;
    config = {
      defaultStrategy = "school";
      strategyOnDischarging = "laziest";
      strategies = {
        "school" = {
          fanSpeedUpdateFrequency = 5;
          movingAverageInterval = 40;
          speedCurve = [
            {
              temp = 45;
              speed = 0;
            }
            {
              temp = 65;
              speed = 15;
            }
            {
              temp = 70;
              speed = 25;
            }
            {
              temp = 85;
              speed = 35;
            }
          ];
        };
        "lazy" = {
          fanSpeedUpdateFrequency = 5;
          movingAverageInterval = 30;
          speedCurve = [
            {
              temp = 0;
              speed = 15;
            }
            {
              temp = 50;
              speed = 15;
            }
            {
              temp = 65;
              speed = 25;
            }
            {
              temp = 70;
              speed = 35;
            }
            {
              temp = 75;
              speed = 50;
            }
            {
              temp = 85;
              speed = 100;
            }
          ];
        };
      };
    };
    disableBatteryTempCheck = false;
  };

  boot.extraModulePackages = [ config.boot.kernelPackages.msi-ec ];
  boot.kernelModules = [ "msi-ec" ];
}
