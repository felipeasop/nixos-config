{
  den.aspects.steam = {
    nixos = {
      programs = {
        steam = {
          enable = true;
          remotePlay.openFirewall = true;
          dedicatedServer.openFirewall = false;
        };
      };
    };

    homeManager = {
      launchBinds.steam = {
        key = "Mod+Shift+S";
        title = "Open Steam";
        command = "steam";
      };

      xdg.configFile."xdg-ninja/ignore".text = ''
        .steam
        .steampid
      '';
    };
  };
}
