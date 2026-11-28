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
                inputs.hjem.nixosModules.default
              ];

              hjem = {
                specialArgs = {inherit inputs;};
                users.${username} = {
                  enable = true;
                  imports = map (module: inputs.self.modules.hjem.${module} or {}) modules;
                };
              };
            }
          ];
      };
  };
}
