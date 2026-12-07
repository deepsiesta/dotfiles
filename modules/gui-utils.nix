{
  flake.modules.nixos.gui-utils = {
    pkgs,
    inputs,
    ...
  }: {
    # TODO: Remove once nixpkgs contains NixOS/nixpkgs#596428
    imports = [inputs.self.modules.nixos.discord-overlay];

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
      ghostty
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
