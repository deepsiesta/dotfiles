{
  flake.modules.nixos.oss-dev = {pkgs, ...}: {
    environment.systemPackages = [
      pkgs.vscodium-fhs
      pkgs.opencode
    ];
  };
}
