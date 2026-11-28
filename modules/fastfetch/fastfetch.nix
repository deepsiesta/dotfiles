{
  flake.modules.hjem.fastfetch = {pkgs, ...}: let
    terminalFontCmd =
      pkgs.writeShellScript "fastfetch-terminal-font"
      # bash
      ''
        font=$(awk -F' *= *' '/^font-family *=/ {print $2}' ~/.config/ghostty/config \
          | sed 's/\([a-z]\)\([A-Z]\)/\1 \2/g')
        size=$(awk -F' *= *' '/^font-size *=/ {print $2}' ~/.config/ghostty/config)
        echo "$font (''${size}pt)"
      '';
    systemAgeCmd =
      pkgs.writeShellScript "fastfetch-system-age"
      # bash
      ''
        f() {
          [ $1 -gt 0 ] && echo "$1 $2$([ $1 -ne 1 ] && echo s) "
        }
        b=$(stat -c %W / 2>/dev/null)
        [ "$b" = "0" ] && b=$(stat -c %Y /)
        d=$(($(date +%s) - b))
        y=$((d / 31536000))
        rem=$((d % 31536000))
        m=$((rem / 2592000))
        day=$(((rem % 2592000) / 86400))
        out="$(f $y year)$(f $m month)$(f $day day)"
        echo "''${out:-Today}"
      '';
    noctaliaThemeCmd =
      pkgs.writeShellScript "fastfetch-noctalia-theme"
      # bash
      ''
        awk -F'"' '
          /^\[/ { in_theme = ($0 == "[theme]") }
          in_theme && /^source *=/ { src = $2 }
          in_theme && /^builtin *=/ { b = $2 }
          in_theme && /^community_palette *=/ { c = $2 }
          in_theme && /^custom_palette *=/ { u = $2 }
          END {
            if (src == "community" && c != "") print c
            else if (src == "custom" && u != "") print u
            else if (src == "wallpaper") print "Wallpaper"
            else if (b != "") print b
          }
        ' ~/.config/noctalia/config.toml ~/.local/state/noctalia/settings.toml 2>/dev/null
      '';
  in {
    xdg.config.files."fastfetch/config.jsonc".text =
      # jsonc
      ''
        {
          "logo": {
            "type": "file",
            "source": "${./logo.txt}",
            "color": {
              "1": "default"
            },
            "padding": {
              "top": 1,
              "right": 4
            }
          },
          "display": {
            "separator": " "
          },
          "modules": [
            "break",
            {
              "type": "title",
              "keyWidth": 10
            },
            "break",
            {
              "type": "os",
              "format": "{3}",
              "key": " ",
              "keyColor": "36"
            },
            {
              "type": "kernel",
              "key": " ",
              "keyColor": "36"
            },
            {
              "type": "cpu",
              "format": "{1}",
              "key": " ",
              "keyColor": "36"
            },
            {
              "type": "gpu",
              "format": "{1} {2}",
              "key": "󰢮 ",
              "keyColor": "36"
            },
            {
              "type": "packages",
              "key": " ",
              "keyColor": "36"
            },
            "break",
            {
              "type": "wm",
              "key": " ",
              "keyColor": "36"
            },
            {
              "type": "command",
              "key": " ",
              "keyColor": "36",
              "text": "${noctaliaThemeCmd}"
            },
            {
              "type": "terminal",
              "key": " ",
              "keyColor": "36"
            },
            {
              "type": "shell",
              "key": " ",
              "keyColor": "36"
            },
            {
              "type": "command",
              "key": " ",
              "keyColor": "36",
              "text": "${terminalFontCmd}"
            },
            "break",
            {
              "type": "command",
              "key": "󰚰 ",
              "text": "echo \"Generation $(readlink /nix/var/nix/profiles/system | cut -d'-' -f2)\""
            },
            {
              "type": "command",
              "key": "󰔠 ",
              "text": "${systemAgeCmd}"
            },
            "break",
            "colors",
            "break",
            "break"
          ]
        }
      '';
  };
}
