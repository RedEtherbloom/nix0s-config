{
  inputs,
  self,
  ...
}: {
  flake = {
    nixosModules.umbriel = {
      imports = [
        self.nixosModules.cachix-noctalia
        inputs.umbriel.nixosModules.default
      ];
      home-manager.sharedModules = [
        self.homeModules.umbriel
      ];

      programs.umbriel.enable = true;
    };
    homeModules.umbriel = {
      config,
      pkgs,
      ...
    }: {
      imports = [
        inputs.umbriel.homeModules.default
      ];

      home.packages = [
        pkgs.xwayland-satellite
      ];

      programs.umbriel = {
        enable = true;
        settings = {
          include = {
            files = [
              "${config.programs.umbriel.package}/share/umbriel/config.toml" # Include default config until keybinds have been transferred
            ];
          };
          include.optional = {
            files = [
              "~/.config/umbriel/local-config.toml"
            ];
          };
          general.autostart = ["noctalia"];
          keybinds = {
            "Mod+F1" = "cheatsheet-toggle";
            "Mod+Return" = "spawn kitty";
            "Mod+N" = {
              action = "submap org";
              repeat = false;
            };
            "submap[org],e" = {
              action = "spawn org-capture";
              submap = "reset";
            };
            "submap[org],Escape" = "submap reset";
          };
        };
      };
    };
  };
}
