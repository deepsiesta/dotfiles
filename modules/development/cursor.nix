{
  flake.modules.nixos.cursor = {pkgs, ...}: {
    environment.systemPackages = [
      pkgs.code-cursor-fhs
      pkgs.cursor-cli
    ];
  };
}
