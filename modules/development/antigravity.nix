{
  flake.modules.nixos.antigravity = {pkgs, ...}: {
    environment.systemPackages = [
      pkgs.antigravity-cli
      pkgs.antigravity-hub
    ];
  };
}
