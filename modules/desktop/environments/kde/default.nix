{ inputs, ... }: {
  flake-file.inputs.plasma-manager = {
    url = "github:nix-community/plasma-manager";
    inputs = {
      nixpkgs.follows = "nixpkgs";
      home-manager.follows = "home-manager";
    };
  };

  den.aspects.kde = {
    nixos = { lib, pkgs, ... }: {
      services = {
        # Padrão do ambiente; um display manager escolhido pelo usuário o substitui.
        displayManager.sddm.enable = lib.mkDefault true;
        desktopManager.plasma6.enable = true;
        orca.enable = false;
      };

      programs.kde-pim.enable = false;

      environment.plasma6.excludePackages = with pkgs.kdePackages; [ discover ];
    };

    homeManager = { config, lib, ... }: {
      imports = [ inputs.plasma-manager.homeModules.plasma-manager ];

      programs.plasma = {
        enable = true;
        # O mesmo sorteio do boot que os outros ambientes usam (features/graphical/wallpaper.nix).
        workspace.wallpaper = config.wallpaper.current;
        kscreenlocker.appearance.wallpaper = config.wallpaper.current;
        session.sessionRestore.restoreOpenApplicationsOnLogin = "startWithEmptySession";
        configFile = {
          krunnerrc.Plugins.krunner_appstreamEnabled = false;
          baloofilerc."Basic Settings".Indexing-Enabled = false;
        };
        # Ao acordar o monitor, a restauração do brilho por DDC/CI falha e o valor real diverge do mostrado.
        powerdevil.AC.dimDisplay.enable = false;
      };

      stylix.targets = {
        kde.enable = true;
        # O lado NixOS já tematiza o Qt pelo Plasma; no Home Manager o alvo
        # só suporta qtct e avisaria com a plataforma kde herdada.
        qt.enable = lib.mkForce false;
      };
    };
  };
}
