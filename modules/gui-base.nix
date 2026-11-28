let
  cursorName = "Bibata-Modern-Classic";
  cursorSize = 24;
  iconTheme = "Sweet-Rainbow";
  fontName = "Noto Sans 12";
  gtkTheme = "adw-gtk3-dark";
in {
  flake.modules.nixos.gui-base = {pkgs, ...}: {
    xdg.portal = {
      enable = true;
      extraPortals = [pkgs.xdg-desktop-portal-gtk];
    };

    environment = {
      systemPackages = with pkgs; [
        wl-clipboard
        candy-icons
        adw-gtk3
        sweet-folders
        bibata-cursors
      ];
      sessionVariables = {
        XCURSOR_THEME = cursorName;
        XCURSOR_SIZE = toString cursorSize;
      };
    };

    programs.dconf = {
      enable = true;
      profiles.user.databases = [
        {
          settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";
        }
      ];
    };

    qt = {
      enable = true;
      platformTheme = "qt5ct";
    };

    services.displayManager.noctalia-greeter = {
      enable = true;
      settings = {
        cursor.size = cursorSize;
        keyboard = {
          layout = "us";
          variant = "altgr-intl";
        };
      };
      cursorTheme = {
        package = pkgs.bibata-cursors;
        name = cursorName;
      };
    };
  };

  flake.modules.hjem.gui-base = {
    config,
    lib,
    pkgs,
    ...
  }: let
    gtkCss = ''
      @import url("noctalia.css");
    '';
    mkGtkIni = extra:
      lib.generators.toINI {} {
        Settings =
          {
            gtk-cursor-theme-name = cursorName;
            gtk-cursor-theme-size = cursorSize;
            gtk-font-name = fontName;
            gtk-icon-theme-name = iconTheme;
          }
          // extra;
      };
    mkQtctConf = ver:
      lib.generators.toINI {} {
        Appearance = {
          color_scheme_path = "${config.xdg.config.directory}/${ver}/colors/noctalia.conf";
          custom_palette = true;
          icon_theme = iconTheme;
          style = "Fusion";
        };
      };
  in {
    systemd.services.xembed-sni-proxy = {
      description = "XEmbed SNI Proxy";
      after = ["graphical-session.target"];
      partOf = ["graphical-session.target"];
      wantedBy = ["graphical-session.target"];
      serviceConfig = {
        ExecStart = "${pkgs.kdePackages.plasma-workspace}/bin/xembedsniproxy";
        Restart = "on-abort";
      };
    };

    files.".icons/default/index.theme".text = ''
      [Icon Theme]
      Name=Default
      Comment=Default Cursor Theme
      Inherits=${cursorName}
    '';

    xdg.config.files = {
      "gtk-3.0/settings.ini".text = mkGtkIni {gtk-theme-name = gtkTheme;};
      "gtk-4.0/settings.ini".text = mkGtkIni {};
      "gtk-3.0/gtk.css".text = gtkCss;
      "gtk-4.0/gtk.css".text = gtkCss;
      "qt5ct/qt5ct.conf".text = mkQtctConf "qt5ct";
      "qt6ct/qt6ct.conf".text = mkQtctConf "qt6ct";
    };
  };
}
