{
  flake.modules.nixos.noctalia = {
    inputs,
    pkgs,
    ...
  }: {
    imports = [
      inputs.noctalia.nixosModules.default
    ];

    programs.noctalia = {
      enable = true;
      package = pkgs.noctalia;

      # Enables NetworkManager, Bluetooth, UPower, and a power profile service.
      recommendedServices.enable = true;
    };
  };
  flake.modules.hjem.noctalia = {osConfig, ...}: {
    xdg.config.files."noctalia/config.toml".source = "${osConfig.programs.nh.flake}/modules/noctalia/config.toml";
  };
}
