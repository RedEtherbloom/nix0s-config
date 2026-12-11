{
  flake.nixosModules.noctalia-greeter = {
    services.displayManager.noctalia-greeter = {
      enable = true;
    };
  };
}
