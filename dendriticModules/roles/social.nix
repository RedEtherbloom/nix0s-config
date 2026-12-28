{self, ...}: {
  flake.homeModules.social = {
    config,
    lib,
    pkgs,
    ...
  }: {
    imports = [
      self.homeModules.flatpak
    ];

    options.roles.social.autostart = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Autostart socials applications";
    };
    config = {
      home.packages = [
        pkgs.telegram-desktop
        pkgs.signal-desktop
        pkgs.threema-desktop

        pkgs.mumble
      ];

      services.flatpak.packages = [
        {
          appId = "moe.sable.client";
          origin = "flathub";
        }
        {
          appId = "com.discordapp.Discord";
          origin = "flathub";
        }
        {
          # Super useful for managing flatpak permissions!
          appId = "com.github.tchx84.Flatseal";
          origin = "flathub";
        }
      ];
      xdg.autostart = lib.mkIf config.roles.social.autostart {
        enable = true;
        entries = let
          signal-non-kde = pkgs.makeDesktopItem {
            name = "signal-desktop-non-kde-autostart";
            desktopName = "Signal Desktop";
            notShowIn = ["KDE"];
            exec = "signal-desktop --password-store=gnome-libsecret %U";
          };
          telegram-desktop-in-tray = pkgs.makeDesktopItem {
            name = "telegram-intray-autostart";
            desktopName = "Telegram Desktop Autostart in tray";
            exec = "${pkgs.telegram-desktop}/bin/Telegram -startintray -- %u";
          };
        in [
          "${telegram-desktop-in-tray}/share/applications/${telegram-desktop-in-tray.name}"
          "${signal-non-kde}/share/applications/${signal-non-kde.name}"
        ];
      };
      xdg.desktopEntries.body-doubling = {
        name = "Body Doubling Free Movement";
        exec = "${pkgs.xdg-utils}/bin/xdg-open discord://-/channels/887345506190250015/894946556397097000";
        icon = "media-playback-start-symbolic";
        comment = "Open the free movement channel in discord.";
      };
    };
  };
}
