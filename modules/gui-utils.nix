{
  flake.modules.nixos.gui-utils = {pkgs, ...}: {
    programs.firefox.enable = true;

    environment.systemPackages = with pkgs; [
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

  flake.modules.hjem.gui-utils = {pkgs, ...}: {
    xdg.data.files."thumbnailers/dds.thumbnailer".text = ''
      [Thumbnailer Entry]
      Exec=sh -c "${pkgs.imagemagick}/bin/convert -thumbnail x%s %i png:%o"
      MimeType=image/x-dds;
    '';

    xdg.config.files."xfce4/helpers.rc".text = ''
      TerminalEmulator=ghostty
      TerminalEmulatorDismissed=true
    '';
  };

  flake.modules.homeManager.gui-utils = _: {
    programs.ghostty = {
      enable = true;
      enableFishIntegration = true;
      settings = {
        theme = "TokyoNight Night";
        font-family = "FiraCode Nerd Font";
        font-size = 12;
        command = "nu";
        working-directory = "home";
        window-inherit-working-directory = false;
        background = "#000000";
        background-opacity = 0.8;
        background-blur = true;
        window-padding-x = 20;
        window-padding-y = 20;
        bell-features = "no-audio,no-system,no-attention";
        quick-terminal-autohide = true;
        quick-terminal-screen = "mouse";
        keybind = [
          "ctrl+shift+p>p=set_font_size:18"
          "ctrl+shift+p>o=reset_font_size"
        ];
      };
    };
  };
}
