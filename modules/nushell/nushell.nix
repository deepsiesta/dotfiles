{
  flake.modules.nixos.nushell = {
    config,
    lib,
    pkgs,
    ...
  }: let
    zoxideInit = pkgs.runCommand "zoxide-nushell-config.nu" {} ''
      ${lib.getExe pkgs.zoxide} init nushell > "$out"
    '';
    carapaceInit = pkgs.runCommand "carapace-nushell-config.nu" {} ''
      HOME=$(mktemp -d) ${lib.getExe pkgs.carapace} _carapace nushell > "$out"
    '';
  in {
    programs.nushell = {
      enable = true;
      interactiveShellInit = ''
        $env.config.hooks.command_not_found = (source ${config.programs.nix-index.package}/etc/profile.d/command-not-found.nu)
        source ${zoxideInit}
        source ${carapaceInit}
      '';
    };
  };

  flake.modules.hjem.nushell = {osConfig, ...}: {
    xdg.config.files."nushell/config.nu".source = "${osConfig.programs.nh.flake}/modules/nushell/config.nu";
  };
}
