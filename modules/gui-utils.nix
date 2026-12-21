{
  flake.modules.nixos.gui-utils = {pkgs, ...}: {
    programs.firefox.enable = true;

    services.gvfs.enable = true;
    xdg.portal.extraPortals = [pkgs.luciole];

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
      ghostty
      luciole
      bubblewrap # Required for Luciole thumbnails
    ];
  };

  flake.modules.hjem.gui-utils = {pkgs, ...}: {
    xdg.data.files."thumbnailers/dds.thumbnailer".text = ''
      [Thumbnailer Entry]
      Exec=sh -c "${pkgs.imagemagick}/bin/convert -thumbnail x%s %i png:%o"
      MimeType=image/x-dds;
    '';

    xdg.config.files."ghostty/config".text = ''
      background = #000000
      background-blur = true
      background-opacity = 0.8
      bell-features = no-audio,no-system,no-attention
      command = nu
      font-family = FiraCode Nerd Font
      font-size = 12
      keybind = ctrl+shift+p>p=set_font_size:18
      keybind = ctrl+shift+p>o=reset_font_size
      quick-terminal-autohide = true
      quick-terminal-screen = mouse
      theme = TokyoNight Night
      window-inherit-working-directory = false
      window-padding-x = 20
      window-padding-y = 20
      working-directory = home
    '';

    xdg.config.files."systemd/user/app-com.mitchellh.ghostty.service".source = "${pkgs.ghostty}/share/systemd/user/app-com.mitchellh.ghostty.service";
  };
}
