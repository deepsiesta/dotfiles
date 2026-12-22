{
  flake.modules.nixos.stargazer = {
    pkgs,
    inputs,
    ...
  }: let
    modules = [
      "common"
      "audio"
      "fonts"
      "gui-utils"
      "gui-base"
      "multimedia"
      "oss-dev"
      "antigravity"
      "umbriel"
      "noctalia"
      "gaming"
      "obs"
      "aagl"
      "podman"
      "nvidia"
      "cuda"
      "neovim"
      "starship"
      "tmux"
      "nushell"
      "fastfetch"
    ];
  in {
    imports = [
      ./hardware-configuration.nix
      (inputs.self.lib.loadHostModules modules "siesta")
    ];

    # Kernel
    boot.kernelPackages = pkgs.linuxPackages_latest;
    hardware.cpu.intel.updateMicrocode = true;

    # Enable firmware updates
    services.fwupd.enable = true;

    # Bootloader.
    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;

    # Enable flakes
    nix.settings.experimental-features = ["nix-command" "flakes"];

    networking.hostName = "stargazer"; # Define your hostname.
    # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

    # Configure network proxy if necessary
    # networking.proxy.default = "http://user:password@proxy:port/";
    # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

    # Logitech wireless support/configuration
    hardware.logitech.wireless.enable = true;
    programs.solaar.enable = true;

    # Keyboard
    programs.bazecor.enable = true;

    # Xbox Controller
    hardware.xone.enable = true;

    # Enable OpenGL
    hardware.graphics.enable = true;

    # Flatpak
    services.flatpak.enable = true;

    host.umbriel.extraAutostart = [
      "solaar --battery-icons symbolic --window hide"
      "steam -silent"
    ];

    hjem.users.siesta.xdg.config.files = {
      "umbriel/display.toml".text =
        # TOML
        ''
          [general]
          xwayland_primary_output = "DP-1"

          [output."HDMI-A-1"]
          mode = "3840x2160@60"
          scale = 2.0
          position = [-1920, 0]

          [output."DP-1"]
          mode = "2560x1440@143.972"
          focus_at_startup = true
        '';
    };

    system.stateVersion = "24.05"; # Do not change this
  };
}
