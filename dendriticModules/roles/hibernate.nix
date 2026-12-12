{
  flake.nixosModules.hibernate = {
    boot.kernelParams = [
      "secretmem.enable=0" # Secretmem inhibits hibernate. Some programs, e.g. bitwarden-desktop, use secretmem if available.
    ];
    systemd.sleep.settings.Sleep = {
      HibernateDelaySec = "4h";
      # HibernateOnACPower = "no"; # Suspicion that this may have broken hibernate in suspend-then-hibernate
    };
    services.logind.settings.Login.HandleLidSwitch = "suspend-then-hibernate";
  };
}
