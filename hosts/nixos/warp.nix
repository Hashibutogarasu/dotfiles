{
  pkgs,
  users,
  ...
}:

let
  jsonPath = "${users.crow.homeDirectory}/dotfiles/config/warp.json";
  mdmPath = "/var/lib/cloudflare-warp/mdm.xml";
in
{
  services.cloudflare-warp = {
    enable = true;
    openFirewall = true;
  };

  systemd.services.cloudflare-warp-mdm = {
    wantedBy = [ "cloudflare-warp.service" ];
    before = [ "cloudflare-warp.service" ];
    path = [
      pkgs.jq
      pkgs.coreutils
    ];
    serviceConfig.Type = "oneshot";
    script = ''
      organization=$(jq -er '.organization' ${jsonPath})
      install -d -m 755 "$(dirname ${mdmPath})"
      cat > ${mdmPath} <<EOF
      <dict>
        <key>organization</key>
        <string>$organization</string>
        <key>auto_connect</key>
        <integer>1</integer>
        <key>onboarding</key>
        <false/>
      </dict>
      EOF
    '';
  };

  networking.firewall = {
    trustedInterfaces = [ "CloudflareWARP" ];
    checkReversePath = "loose";
  };
}
