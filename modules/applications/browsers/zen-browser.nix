{ inputs, ... }: {
  flake-file.inputs.zen-browser = {
    url = "github:0xc000022070/zen-browser-flake";
    inputs = {
      nixpkgs.follows = "nixpkgs";
      home-manager.follows = "home-manager";
    };
  };

  default-apps.browser.zen-browser = {
    desktopId = "zen-beta.desktop";
    privateFlag = "--private-window";
  };

  den.aspects.zen-browser = {
    homeManager = { pkgs, ... }: {
      imports = [ inputs.zen-browser.homeModules.beta ];

      stylix.targets.zen-browser = {
        enable = true;
        profileNames = [ "default" ];
      };

      programs.zen-browser = {
        enable = true;

        # O SVG traz a margem de ícone do macOS; o recorte o deixa do tamanho dos demais.
        icon =
          pkgs.runCommand "zen-color-coral.svg"
            {
              src = pkgs.fetchurl {
                url = "https://raw.githubusercontent.com/zen-browser/branding-archive/fad9cfe9346a5bfe6c181f94014143978c9c233b/Official/SVG/Zen-Color-Coral.svg";
                hash = "sha256-6VR8UMqImhhbZrYJXideXpEDFOsEUR330D8D0QmhD80=";
              };
            }
            ''
              substitute $src $out --replace-fail 'viewBox="0 0 1024 1024"' 'viewBox="82 82 860 860"'
            '';

        policies = {
          DisableAppUpdate = true; # Nix já gerencia updates
          DisableTelemetry = true;
          DisableFirefoxStudies = true;
          DisablePocket = true;
          DisableFeedbackCommands = true;
          DontCheckDefaultBrowser = true;
          OfferToSaveLogins = true;

          ExtensionSettings."uBlock0@raymondhill.net" = {
            install_url = "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi";
            installation_mode = "force_installed";
            private_browsing = true;
          };

          EnableTrackingProtection = {
            Value = true;
            Locked = true;
            Cryptomining = true;
            Fingerprinting = true;
          };
        };

        profiles.default = {
          presets.betterfox.enable = true;

          settings = {
            "zen.view.compact.enable-at-startup" = true;
            "zen.workspaces.continue-where-left-off" = true;
            # Sem mkDefault: precisa vencer o preset betterfox, que desativa isso.
            "browser.startup.page" = 3;
          };

          search = {
            force = true;
            default = "ddg";
            engines = {
              google.metaData.alias = "@g";
              ddg.metaData.alias = "@ddg";
            };
          };

          containersForce = true;
          containers.Faculdade = {
            color = "orange";
            icon = "briefcase";
          };

          spacesForce = true;
          spaces = {
            "Lazer" = {
              id = "740c3c0d-08f4-4c31-b64c-16bf57f75fe7";
              position = 1000;
              icon = "🦣";
            };

            "Projetos" = {
              id = "f347ce01-3e2d-45d7-b13d-dd9544964b60";
              position = 2000;
              icon = "🫡";
            };

            "Faculdade" = {
              id = "7c9ee082-757b-425f-9c7b-7d029686cee4";
              position = 4000;
              icon = "🥵";
              container = 1;
            };
          };
        };
      };
    };
  };
}
