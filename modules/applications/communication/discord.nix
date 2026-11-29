{ inputs, ... }: {
  flake-file.inputs = {
    nixcord = {
      url = "github:4evy/nixcord";
      # Os demais só servem ao CI, devShells e packages do nixcord, que esta config não usa;
      # o nix-darwin, só ao macOS.
      inputs = {
        nixpkgs.follows = "nixpkgs";
        nixpkgs-ci.follows = "nixpkgs";
        nixpkgs-packages.follows = "nixpkgs";
        home-manager.follows = "home-manager";
        treefmt-nix.follows = "treefmt-nix";
        nix-darwin.follows = "";
      };
    };
  };

  den.aspects.discord = {
    # O wrapper do Discord liga o speech-dispatcher sem esta variável.
    nixos = {
      environment.sessionVariables.NIXOS_SPEECH = "False";
    };

    homeManager = { ... }: {
      imports = [ inputs.nixcord.homeModules.nixcord ];

      stylix.targets.nixcord.enable = true;

      programs.nixcord = {
        enable = true;

        discord = {
          vencord.enable = true;
          krisp.enable = true;

          settings = {
            enableHardwareAcceleration = false;
            openasar = {
              setup = true;
              # "perf" só soma flags de GPU (inúteis sem aceleração) e força a dGPU no laptop.
              cmdPreset = "battery";
              noTrack = true;
              noTyping = false;
              themeSync = true;
              quickstart = false;
              multiInstance = false;
            };
          };
        };

        config = {
          autoUpdate = true;
          autoUpdateNotification = true;

          plugins = {
            # Correções de conteúdo e navegação
            fullSearchContext.enable = true;
            messageLinkEmbeds.enable = true;
            unindent.enable = true;
            validReply.enable = true;
            validUser.enable = true;

            # Interface e mídia
            betterSettings.enable = true;
            betterSessions.enable = true;
            copyFileContents.enable = true;
            imageZoom.enable = true;
            replyTimestamp.enable = true;
            viewIcons.enable = true;

            # QOL
            clearUrls.enable = true;
            noTypingAnimation.enable = true;
          };
        };
      };
    };
  };
}
