{pkgs, ...}: {
  environment.systemPackages = with pkgs; [
    brightnessctl
    pavucontrol
    obs-studio
    signal-desktop
  ];
}
