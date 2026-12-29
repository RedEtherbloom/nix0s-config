{self, ...}: {
  # TODO: Split out into seperate e.g. language modules
  flake.homeModules.development = {
    config,
    lib,
    osConfig,
    pkgs,
    ...
  }: let
    cfg = config.myOptions.roles.development;
  in {
    imports = [
      self.homeModules.email
    ];

    options.myOptions.roles.development = {
      rust = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Rust toolchain and dev tools.";
      };
      java = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Java and vscode pack.";
      };
      python = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Python tooling and vscode plugins.";
      };
      docker = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Enable docker service and docker vscode plugin.";
      };
      nix = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Enable Nix dev tools and VS-Code plugins.";
      };
      openscad = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "OpenSCAD and VS-Code plugin.";
      };
      vscode = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Enable VS-Code and plugins.";
      };
      vscode-accessibility = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Enable VS-Code accesibility plugins.";
      };
      electronics = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Electronics toolchain.";
      };
      three-d-printing = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "3d printing toolchain and tools.";
      };
      reverseEngineering = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Reverse engineering toolchain.";
      };
      network-analysis = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Toolchain for network analysis.";
      };
      git = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Git and accompanying defaults.";
      };
      github = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Useful extensions and tools for github.";
      };
      jj = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Jj and accompanying defaults.";
      };
      copilot = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Install the Github Copilot extension.";
      };
      direnv = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Enable direnv.";
      };
      go = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Enable go.";
      };
      mcu = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Enable MCU tools.";
      };
      fren-coding = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "A fren shared with us :3.";
      };
    };

    config = (
      lib.mkMerge [
        {
          home.packages =
            [
              pkgs.just
              pkgs.godot
              # renderdoc # Debugging render scenes for Minecraft
              (pkgs.dotnetCorePackages.combinePackages [
                pkgs.dotnetCorePackages.sdk_10_0
                pkgs.dotnetCorePackages.sdk_8_0
              ])
              pkgs.csharpier
              pkgs.mono
              pkgs.omnisharp-roslyn
            ]
            ++ lib.optionals cfg.rust [
              pkgs.clang
              pkgs.clang-tools
              pkgs.pkg-config
              pkgs.rustup
            ]
            ++ lib.optionals cfg.openscad [
              pkgs.openscad-unstable
            ]
            # IDEA: Reference main dev-shell
            ++ lib.optionals cfg.nix (
              [
                pkgs.lixPackageSets.latest.nixos-rebuild
                pkgs.lixPackageSets.latest.nix-fast-build
                pkgs.lixPackageSets.latest.nix-direnv
                pkgs.lixPackageSets.latest.nix-init
                pkgs.lixPackageSets.latest.nix-update
                pkgs.lixPackageSets.latest.nixos-anywhere
                pkgs.lixPackageSets.latest.colmena
                pkgs.lixPackageSets.latest.nixpkgs-review
                pkgs.lixPackageSets.latest.nix-eval-jobs
                # FIX: 28-12-2026
                pkgs.nixpkgs-unstable-small.lixPackageSets.latest.nix-du
                pkgs.lixPackageSets.latest.nurl
              ]
              ++ [
                pkgs.alejandra
                pkgs.nixd
                pkgs.direnv
                pkgs.nix-tree
              ]
            )
            ++ lib.optionals cfg.electronics [
              pkgs.kicad-small
            ]
            ++ lib.optionals cfg.three-d-printing [
              pkgs.nixpkgs-unstable-small.prusa-slicer
            ]
            ++ lib.optionals cfg.reverseEngineering [
              pkgs.ghidra
            ]
            ++ lib.optionals cfg.network-analysis [
              pkgs.nmap
              pkgs.wireshark
            ]
            ++ lib.optionals cfg.python [
              pkgs.python3Packages.flake8
            ]
            ++ lib.optionals cfg.git [
              pkgs.gitFull
              pkgs.git-lfs
              pkgs.git-xet
              pkgs.git-filter-repo
            ]
            ++ lib.optionals cfg.mcu [
              # FIX: Disabled 28-12-2026, due to broken build
              # pkgs.platformio
              pkgs.esptool
              pkgs.espflash
              pkgs.probe-rs-tools
            ];

          programs.go.enable = cfg.go;
          programs.devenv = {
            enable = true;
            package = pkgs.nixpkgs-unstable-small.devenv;
          };
        }
        (lib.mkIf cfg.git {
          sops.templates."git-smtp-password".content = ''
            [sendemail]
                    smtpUser = "${config.accounts.email.accounts."Main-Mailbox".userName}"
                    smtpPass = "${config.sops.placeholder."primary-mailbox/password"}"
          '';
          programs = {
            git = {
              enable = true;
              package = pkgs.gitFull;
              settings = {
                user = {
                  name = "RedEtherbloom";
                  email = "etherbloom@mailbox.org";
                };
                sendemail = {
                  smtpServer = "smtp.mailbox.org";
                  smtpServerPort = 587;
                  smtpEncryption = "tls";
                  from = "etherbloom@mailbox.org";
                };
                push.autoSetupRemote = true;
              };
              includes = [
                {
                  path = config.sops.templates."git-smtp-password".path;
                }
              ];
            };
            lazygit = {
              enable = true;
              settings.git.overrideGpg = true;
            };
          };
        })
        (lib.mkIf cfg.github {
          programs = {
            gh-dash.enable = true;
            gh.enable = true;
          };
        })
        (lib.mkIf cfg.jj {
          programs = {
            jjui = {
              enable = true;
            };
            jujutsu = {
              enable = true;
              settings.user = {
                name = "RedEtherbloom";
                email = "etherbloom@mailbox.org";
              };
            };
          };
          home.packages = [
            pkgs.lazyjj
            pkgs.jj-fzf
          ];
        })
        (lib.mkIf cfg.java {
          programs.java = {
            enable = true;
            package = pkgs.jdk25;
          };
        })
        (lib.mkIf cfg.direnv {
          programs.direnv = {
            enable = true;
            nix-direnv.enable = true;
          };
        })
        (lib.mkIf osConfig.security.ownAdditional.yubikey {
          programs.git = {
            signing = {
              format = "openpgp";
              key = "341EB1EADB36EC0AC809FBE7BA719C19A950A2F3";
              signByDefault = lib.mkDefault false;
            };
          };
        })
        (lib.mkIf cfg.fren-coding {
          programs.pi-coding-agent.enable = true;
          home.file.".pi/agent/models.json".text = builtins.toJSON {
            providers.astarion-litellm = {
              baseUrl = "http://100.74.165.55:4000/v1";
              apiKey = "not-needed";
              api = "openai-responses";

              models = [
                {
                  id = "astra";
                  name = "Astra";
                  reasoning = true;
                  input = [
                    "text"
                    "image"
                  ];
                  contextWindow = 272000;
                  maxTokens = 128000;
                }
                {
                  id = "sol";
                  name = "Sol via astarion";
                  reasoning = true;
                  input = [
                    "text"
                    "image"
                  ];
                  contextWindow = 272000;
                  maxTokens = 128000;
                }
                {
                  id = "terra";
                  name = "Terra via astarion";
                  reasoning = true;
                  input = [
                    "text"
                    "image"
                  ];
                  contextWindow = 272000;
                  maxTokens = 128000;
                }
                {
                  id = "luna";
                  name = "Luna via astarion";
                  reasoning = true;
                  input = [
                    "text"
                    "image"
                  ];
                  contextWindow = 272000;
                  maxTokens = 128000;
                }
              ];
            };
          };
        })
      ]
    );
  };
}
