{
  inputs,
  self,
  ...
}: {
  flake = {
    nixosModules.luciole = {
      home-manager.sharedModules = [
        self.homeModules.luciole
      ];
      services = {
        gvfs.enable = true;
        avahi.enable = true; # mDNS discovery
      };
    };
    homeModules.luciole = {
      imports = [
        inputs.luciole.homeModules.default
      ];
      programs.luciole.enable = true;
    };
  };
}
