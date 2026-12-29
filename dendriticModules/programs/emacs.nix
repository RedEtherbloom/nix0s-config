{self, ...}: {
  flake = {
    nixosModules.emacs = {
      home-manager.sharedModules = [
        self.homeModules.emacs
      ];
    };
    homeModules.emacs = {pkgs, ...}: {
      home.packages = [
        # Emacs
        pkgs.gitFull
        pkgs.ripgrep
        pkgs.coreutils
        pkgs.fd
        pkgs.clang
        pkgs.pandoc # Markdown
        pkgs.gopls
        pkgs.gomodifytags
        pkgs.gotests
        pkgs.gore
        pkgs.ledger # Compatible with hledger?
        pkgs.nixfmt # Mostly to get rid of the warning.
        pkgs.isort
        pkgs.pipenv
        pkgs.uv
        pkgs.go-grip
        pkgs.gnumake
        pkgs.cmake
        pkgs.libtool
        pkgs.bash
        pkgs.nodejs
        pkgs.graphviz-nox
        pkgs.python314Packages.black
        pkgs.python314Packages.pyflakes
        pkgs.python314Packages.pytest
        pkgs.scrot
        # alarm-clock
        pkgs.mpg123
        pkgs.libnotify

        pkgs.kdePackages.ocean-sound-theme # Alarm sounds
      ];
      home.sessionPath = [
        "$HOME/.emacs.d/bin" # TODO: Move to emacs role
      ];
      services.emacs = {
        enable = true;
        client.enable = true;
        defaultEditor = true;
        socketActivation.enable = true;
        startWithUserSession = true;
      };
      programs.emacs = {
        enable = true;
        package = pkgs.emacs;
      };
      # TODO: Neccessary?
      systemd.user.services.emacs.Unit.X-SwitchMethod = "keep-old";
      systemd.user.sockets.emacs.Unit.X-SwitchMethod = "keep-old";
    };
  };
}
