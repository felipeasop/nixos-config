{
  den.aspects.essential = {
    nixos = {
      nix = {
        channel.enable = false;
        # Builds cedem CPU e disco para a sessão gráfica.
        daemonCPUSchedPolicy = "idle";
        daemonIOSchedClass = "idle";
        settings = {
          experimental-features = [
            "nix-command"
            "flakes"
          ];

          substituters = [ "https://nix-community.cachix.org" ];
          trusted-public-keys = [ "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs=" ];
        };
        optimise = {
          automatic = true;
          dates = [ "weekly" ];
        };
      };
    };
  };
}
