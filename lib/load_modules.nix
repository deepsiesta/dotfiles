{inputs, ...}: {
  flake.lib = {
    loadHostModules = modules: username:
      assert builtins.isList modules;
      assert builtins.isString username; {
        imports =
          (map (module: inputs.self.modules.nixos.${module} or {}) modules)
          ++ [
            {
              imports = [
                inputs.home-manager.nixosModules.home-manager
                inputs.hjem.nixosModules.default
              ];

              home-manager = {
                extraSpecialArgs = {inherit inputs;};
                users.${username} = {
                  home.username = username;
                  home.homeDirectory = "/home/${username}";
                  programs.home-manager.enable = true;
                  imports =
                    [
                      (
                        {osConfig, ...}: {
                          home.stateVersion = osConfig.system.stateVersion;
                        }
                      )
                    ]
                    ++ map (module: inputs.self.modules.homeManager.${module} or {}) modules;
                };
              };

              hjem = {
                specialArgs = {inherit inputs;};
                users.${username} = {
                  enable = true;
                  imports = map (module: inputs.self.modules.hjem.${module} or {}) modules;
                };
              };

              # Temporary during side-by-side migration: let HM unlink removed files before Hjem links replacements
              systemd.services."hjem-activate@".after = ["home-manager-${username}.service"];
            }
          ];
      };
  };
}
