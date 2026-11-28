{
  flake.modules.nixos.gui-utils = {pkgs, ...}: {
    programs.firefox.enable = true;

    environment.systemPackages = with pkgs; [
      kitty
      bitwarden-desktop
      thud
      xarchiver
      discord
      gimp3
      qbittorrent
      insync
      ffmpegthumbnailer
      kdePackages.okular
      obsidian
    ];
  };

  flake.modules.homeManager.gui-utils = {
    pkgs,
    lib,
    config,
    ...
  }: {
    options.host.terminal.quickAccessLines = lib.mkOption {
      type = lib.types.int;
      default = 32;
      description = "Number of lines for the quick access terminal";
    };

    config = {
      home.file = {
        ".local/share/thumbnailers/dds.thumbnailer".text = ''
          [Thumbnailer Entry]
          Exec=sh -c "${pkgs.imagemagick}/bin/convert -thumbnail x%s %i png:%o"
          MimeType=image/x-dds;
        '';
      };

      xdg.configFile."xfce4/helpers.rc".text = ''
        TerminalEmulator=kitty
        TerminalEmulatorDismissed=true
      '';

      xdg.configFile."kitty/quick-access-terminal.conf".text = ''
        lines ${toString config.host.terminal.quickAccessLines}
        edge top
        hide_on_focus_loss yes
        kitty_override window_padding_width 20
        background_opacity 0.7
      '';

      programs.kitty = {
        enable = true;
        themeFile = "tokyo_night_night";
        font = {
          name = "FiraCode Nerd Font";
          size = 12;
        };
        settings = {
          shell = "nu";
          background = "#000000";
          background_opacity = "0.8";
          window_padding_width = 20;
          enable_audio_bell = "no";
          window_alert_on_bell = "no";
          auto_reload_config = -1;
          background_blur = 1;
        };
        keybindings = {
          "ctrl+shift+p>p" = "change_font_size all 18.0";
          "ctrl+shift+p>o" = "change_font_size all 0";
        };
        shellIntegration.enableFishIntegration = true;
      };

      programs.ghostty = {
        enable = true;
        enableFishIntegration = true;
        settings = {
          theme = "TokyoNight Night";
          font-family = "FiraCode Nerd Font";
          font-size = 12;
          command = "nu";
          background = "#000000";
          background-opacity = 0.8;
          background-blur = true;
          window-padding-x = 20;
          window-padding-y = 20;
          bell-features = "no-audio,no-system,no-attention";
          keybind = [
            "ctrl+shift+p>p=set_font_size:18"
            "ctrl+shift+p>o=reset_font_size"
          ];
        };
      };
    };
  };
}
