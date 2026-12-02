{
  config,
  lib,
  pkgs,
  users,
  ...
}:

{
  services.openssh = {
    enable = true;
    openFirewall = true;
    authorizedKeysFiles = [
      ".ssh/authorized_keys"
      ".ssh/generated/system_key.pub"
    ];
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      AuthenticationMethods = "publickey";
      PermitRootLogin = "no";
      AllowUsers = [ users.crow.name ];
      MaxAuthTries = 3;
      PerSourcePenalties = "crash:3600s authfail:3600s max:86400s";
    };
  };

  networking.firewall.allowedTCPPorts = [
    25570
    25566
  ];

  services.fprintd = {
    enable = true;
    package = pkgs.fprintd-tod;
    tod = {
      enable = true;
      driver = pkgs.libfprint-2-tod1-broadcom-cv3plus;
    };
  };

  services.ratbagd.enable = true;

  services.printing.enable = true;

  environment.systemPackages = [
    pkgs.pkg-config
    pkgs.flatpak
    pkgs.cloudflared
  ];
  environment.variables.PKG_CONFIG_PATH = "${pkgs.openssl.dev}/lib/pkgconfig";
  services.flatpak.enable = true;
  systemd.tmpfiles.settings."flatpak-global-overrides"."/var/lib/flatpak/overrides/global"."L+".argument =
    "${pkgs.writeText "flatpak-global-overrides" ''
      [Environment]
      __NV_PRIME_RENDER_OFFLOAD=1
      __NV_PRIME_RENDER_OFFLOAD_PROVIDER=NVIDIA-G0
      __GLX_VENDOR_LIBRARY_NAME=nvidia
      __VK_LAYER_NV_optimus=NVIDIA_only
    ''}";

  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };
}
