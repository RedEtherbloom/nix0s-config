{
  flake.nixosModules.hibernate = {
    boot.kernelParams = [
      "secretmem.enable=0" # Secretmem inhibits hibernate. Some programs, e.g. bitwarden-desktop, use secretmem if available.
    ];
    systemd.sleep.settings.Sleep = {
      HibernateDelaySec = "2h";
      HibernateOnACPower = "no";
    };
    services.logind.settings.Login.HandleLidSwitch = "suspend-then-hibernate";
  };
}
