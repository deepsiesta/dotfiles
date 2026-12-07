{
  flake.modules.nixos.claude = {pkgs, ...}: {
    environment.systemPackages = [
      pkgs.claude-code
    ];
  };
}
