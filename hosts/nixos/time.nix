{ ... }:

{
  time.timeZone = "Asia/Tokyo";

  # Keep the kernel from registering the BIOS RTC, so it is neither read nor written through it.
  boot.kernelParams = [ "initcall_blacklist=cmos_init" ];

  # chrony without rtcsync leaves the kernel clock flagged unsynchronized,
  # which also disables the kernel's periodic RTC write-back.
  services.chrony = {
    enable = true;
    servers = [ "ntp.nict.jp" ];
    enableRTCTrimming = false;
  };
}
