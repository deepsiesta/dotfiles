{
  flake.modules.nixos.niri = {pkgs, ...}: {
    programs.niri.enable = true;
    services.gnome.gnome-keyring.enable = true;
    services.accounts-daemon.enable = true;

    environment.systemPackages = with pkgs; [
      xwayland-satellite
      jq
    ];

    environment.sessionVariables.NIXOS_OZONE_WL = "1";
  };

  flake.modules.hjem.niri = {osConfig, ...}: {
    xdg.config.files."niri/config.kdl".source = "${osConfig.programs.nh.flake}/modules/niri/config.kdl";
  };
}
