{
  flake.modules.nixos.umbriel = {
    config,
    lib,
    pkgs,
    ...
  }: let
    umbrielPickKill = pkgs.writeShellApplication {
      name = "umbriel-pick-kill";
      runtimeInputs = [
        config.programs.umbriel.package
        pkgs.jq
        pkgs.slurp
      ];
      text = ''
        outputs="$(umbriel outputs --json)"
        windows="$(umbriel windows --json)"

        boxes="$(
          jq -rn \
            --argjson outputs "$outputs" \
            --argjson windows "$windows" \
            '
            ($outputs | map(select(.enabled) | {
              (.name): {
                x: .position.x,
                y: .position.y,
                r: (.position.x + .logical_size.width),
                b: (.position.y + .logical_size.height)
              }
            }) | add // {}) as $outs
            | $windows
            | map(select(.visible and (.id | length > 0) and .w > 0 and .h > 0))
            | sort_by(if .pinned then 2 elif .floating then 1 else 0 end)
            | .[]
            | if (.floating or .pinned) then
                {x: (.x | floor), y: (.y | floor), w: (.w | floor), h: (.h | floor), id}
              else
                ($outs[.output]) as $o
                | if $o == null then empty
                  else
                    (([.x, $o.x] | max) | floor) as $x1
                    | (([.y, $o.y] | max) | floor) as $y1
                    | (([(.x + .w), $o.r] | min) | floor) as $x2
                    | (([(.y + .h), $o.b] | min) | floor) as $y2
                    | select($x2 > $x1 and $y2 > $y1)
                    | {x: $x1, y: $y1, w: ($x2 - $x1), h: ($y2 - $y1), id}
                  end
              end
            | "\(.x),\(.y) \(.w)x\(.h) \(.id)"
            '
        )"

        [ -n "$boxes" ] || exit 0

        id="$(printf '%s\n' "$boxes" | slurp -r -f '%l' -c '#ff5555ff' -s '#ff555522' -B '#00000000' -b '#00000033' || true)"
        [ -n "$id" ] || exit 0

        umbriel msg window-kill "$id"
      '';
    };
  in {
    options.host.umbriel.extraAutostart = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [];
      description = "Host-specific commands appended to Umbriel's general.autostart.";
    };

    config = {
      programs.umbriel.enable = true;

      services.gnome.gnome-keyring.enable = true;
      services.accounts-daemon.enable = true;

      environment.systemPackages = with pkgs; [
        jq
        umbrielPickKill
      ];

      environment.sessionVariables.NIXOS_OZONE_WL = "1";
    };
  };

  flake.modules.hjem.umbriel = {
    osConfig,
    pkgs,
    ...
  }: let
    tomlFormat = pkgs.formats.toml {};
    baseAutostart = [
      "noctalia"
      "discord --start-minimized"
    ];
  in {
    # Include live-editable repo config first, then generated autostart and per-host overrides.
    xdg.config.files = {
      "umbriel/autostart.toml".source = tomlFormat.generate "umbriel-autostart.toml" {
        general.autostart = baseAutostart ++ osConfig.host.umbriel.extraAutostart;
      };

      "umbriel/config.toml".text = ''
        [include]
        files = [
          "${osConfig.programs.nh.flake}/modules/umbriel/config.toml",
          "~/.config/umbriel/autostart.toml",
        ]

        [include.optional]
        files = [
          "~/.config/umbriel/display.toml",
          "~/.config/umbriel/extra.toml",
        ]
      '';
    };
  };
}
