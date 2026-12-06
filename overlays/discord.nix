{
  flake.modules.nixos.discord-overlay = _: {
    nixpkgs.overlays = [
      (final: prev: {
        discord = prev.discord.override {
          unwrappedDiscord = prev.discord.unwrappedDiscord.overrideAttrs (old: {
            nativeBuildInputs = (old.nativeBuildInputs or []) ++ [final.jq];
            postInstall =
              (old.postInstall or "")
              + ''
                for app in $out/opt/*/; do
                  jq --arg root "''${app}modules" '. + { disableUpdater: true, localModulesRoot: $root }' \
                    "$app/resources/build_info.json" > build_info.json
                  install -m444 build_info.json "$app/resources/build_info.json"
                done
              '';
          });
        };
      })
    ];
  };
}
