{ lib, pkgs, ... }:

let
  runtimeLibraries = with pkgs; [
    vulkan-loader
    libglvnd
    libgbm
    libdrm
    libx11
    libxext
    libxcursor
    libxrandr
    libxxf86vm
    libxi
    libXrender
    libxinerama
    libxfixes
    libXScrnSaver
    libXtst
    libxcb
    libxkbcommon
    wayland
    libdecor
    udev
    dbus
    libusb1
    pipewire
    openal
    libpulseaudio
    alsa-lib
    flite
  ];
in
{
  environment.systemPackages = with pkgs; [
    vulkan-loader
    vulkan-tools
    vulkan-validation-layers
    libglvnd
    mesa-demos
  ];

  environment.sessionVariables.LD_LIBRARY_PATH = "${lib.makeLibraryPath runtimeLibraries}:/run/opengl-driver/lib";
}
